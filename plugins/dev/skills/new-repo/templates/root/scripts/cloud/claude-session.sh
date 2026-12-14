#!/usr/bin/env bash
# Claude Code cloud session entry for <app> — runs from the SessionStart hook in
# .claude/settings.json on every session start/resume (cloud only; exits at once
# on a laptop). Docs split: the environment's setup script provisions the VM
# (fleet toolchain script — hq docs/tools/cloud-runbook.md); THIS does project
# setup: toolchain guard -> npm read token -> install.sh -> start.sh.
#
# Env (claude.ai/code environment form). Per-repo keys win over generic ones, so
# one environment can hold every repo's identity:
#   INFISICAL_CLIENT_ID_APP / INFISICAL_CLIENT_SECRET_APP   (or INFISICAL_CLIENT_ID/_SECRET)
#   CLOUD_PG_IMAGE   optional (Postgres via Docker instead of the built-in PG16)
# Usage: claude-session.sh [--install-only]
set -uo pipefail
[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0
cd "$(git rev-parse --show-toplevel 2>/dev/null || dirname "$(dirname "$(dirname "$(readlink -f "$0")")")")"
SUDO=""; if [ "$(id -u)" != 0 ] && command -v sudo >/dev/null 2>&1; then SUDO="sudo -n"; fi
export PATH="/usr/local/bin:${PATH}"
# Anthropic's VM puts /opt/node22/bin ahead of /usr/local/bin in interactive shells; point it at Node 24.
if [ -d /opt/node22/bin ] && [ -x /usr/local/bin/node ]; then
  for b in node npm npx corepack; do [ -e "/usr/local/bin/$b" ] && { $SUDO ln -sf "/usr/local/bin/$b" "/opt/node22/bin/$b" 2>/dev/null || true; }; done
fi
LOG=/tmp/cloud-session.log; : > "$LOG"

# --- Per-repo identity -> generic names the scripts expect -------------------
export INFISICAL_CLIENT_ID="${INFISICAL_CLIENT_ID_APP:-${INFISICAL_CLIENT_ID:-}}"
export INFISICAL_CLIENT_SECRET="${INFISICAL_CLIENT_SECRET_APP:-${INFISICAL_CLIENT_SECRET:-}}"
export INFISICAL_PROJECT_ID="${INFISICAL_PROJECT_ID:-<infisical-project-id>}"


# --- Toolchain guard (no-op when the environment's setup script ran) ----------
NODE_VERSION="${NODE_VERSION:-24.16.0}"; INFISICAL_VERSION="${INFISICAL_VERSION:-0.43.126}"
if ! node --version 2>/dev/null | grep -q "^v${NODE_VERSION}$"; then
  curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz" | $SUDO tar -xJ -C /usr/local --strip-components=1 --no-same-owner || echo "WARNING: could not install Node ${NODE_VERSION}" >&2
fi
# Infisical CLI ships via npm (and an apt repo) — there are no GitHub release binaries.
command -v infisical >/dev/null 2>&1 \
  || $SUDO npm i -g "@infisical/cli@${INFISICAL_VERSION}" >/dev/null 2>&1 \
  || npm i -g "@infisical/cli@${INFISICAL_VERSION}" >/dev/null 2>&1 \
  || { command -v apt-get >/dev/null 2>&1 && curl -1sLf https://artifacts-cli.infisical.com/setup.deb.sh | $SUDO bash >/dev/null 2>&1 && $SUDO apt-get install -y infisical >/dev/null 2>&1; } \
  || echo "WARNING: could not install the Infisical CLI — secrets and @bokendell/* installs will fail"
command -v cloudflared >/dev/null 2>&1 || { $SUDO curl -fsSL -o /usr/local/bin/cloudflared https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 && $SUDO chmod +x /usr/local/bin/cloudflared; } || true

# --- npm read token for install.sh (never printed) ---------------------------
# NODE_AUTH_TOKEN must be the npm token, not a GitHub PAT: install.sh writes it into ~/.npmrc as
# npmjs auth, and start.sh skips its own Infisical lookup when the variable is set.
if [ -z "${NODE_AUTH_TOKEN:-}" ] && [ -n "$INFISICAL_CLIENT_ID" ] && [ -n "$INFISICAL_CLIENT_SECRET" ] && command -v infisical >/dev/null 2>&1; then
  _T="$(infisical login --method=universal-auth --client-id="$INFISICAL_CLIENT_ID" --client-secret="$INFISICAL_CLIENT_SECRET" --silent --plain 2>/dev/null || true)"
  [ -n "$_T" ] && NODE_AUTH_TOKEN="$(INFISICAL_TOKEN="$_T" infisical secrets get NPM_READ_TOKEN --projectId="$INFISICAL_PROJECT_ID" --path=/infrastructure/npm --env=production --plain --silent 2>/dev/null || true)"
  export NODE_AUTH_TOKEN; unset _T
fi

# --- Project setup (install.sh is idempotent; fast when node_modules is present) --
bash scripts/cloud/install.sh 2>&1 | tee -a "$LOG" || echo "WARNING: install.sh failed — see $LOG"
[ "${1:-}" = "--install-only" ] && exit 0
# Docker daemon (Postgres via CLOUD_PG_IMAGE, Testcontainers). Files survive the env cache; processes don't.
if command -v docker >/dev/null 2>&1 && ! docker info >/dev/null 2>&1; then
  $SUDO service docker start >/dev/null 2>&1 || ( $SUDO nohup dockerd >/tmp/dockerd.log 2>&1 & ) || true
  for _ in $(seq 1 30); do docker info >/dev/null 2>&1 && break; sleep 1; done
  docker info >/dev/null 2>&1 || echo "WARNING: Docker daemon did not start (see /tmp/dockerd.log)"
fi
bash scripts/cloud/start.sh 2>&1 | tee -a "$LOG" || echo "WARNING: start.sh failed — see $LOG"
echo "claude-session.sh done — full output in $LOG"
exit 0
