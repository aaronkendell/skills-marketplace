#!/usr/bin/env bash
# Per-boot reconciliation for cloud VMs (the Claude Code cloud SessionStart hook). Idempotent, returns quickly, no foreground servers.
# Template variant: Infisical identity only. A DB repo copies golf's start.sh
# (Postgres: Docker image if CLOUD_PG_IMAGE, else baked cluster; migrations; Redis).
set -euo pipefail
export PATH="/usr/local/bin:${PATH}"

# Reconstruct ~/.config/bokendell/infisical.json (account: <app>) from the env
# so `swarm run` / `infisical run` authenticate exactly as on a laptop.
if [ -n "${INFISICAL_CLIENT_ID:-}" ] && [ -n "${INFISICAL_CLIENT_SECRET:-}" ]; then
  INFISICAL_PROJECT_ID="${INFISICAL_PROJECT_ID:-<infisical-project-id>}" node -e '
    const fs = require("node:fs"), os = require("node:os"), path = require("node:path");
    const dir = path.join(os.homedir(), ".config", "bokendell"); fs.mkdirSync(dir, { recursive: true });
    const identity = { clientId: process.env.INFISICAL_CLIENT_ID, clientSecret: process.env.INFISICAL_CLIENT_SECRET, projectId: process.env.INFISICAL_PROJECT_ID };
    fs.writeFileSync(path.join(dir, "infisical.json"), JSON.stringify({ accounts: { "<app>": identity } }, null, 2), { mode: 0o600 });
  '
  echo "Infisical machine identity configured (account: <app>)."
else
  echo "INFISICAL_CLIENT_ID/INFISICAL_CLIENT_SECRET not set — 'swarm run' cannot inject app secrets." >&2
fi


# --- npm read token: pnpm (~/.npmrc) (every boot) ---------------------------
# install.sh writes ~/.npmrc as `${NODE_AUTH_TOKEN}`; Claude Code cloud shells don't
# carry hook-time vars, so write the literal token (0600) each boot — it never lands
# in a snapshot. The npm token cannot log Docker into an image registry; a DB repo
# copies golf's registry login alongside this.
_PKG="${NODE_AUTH_TOKEN:-}"
if [ -z "$_PKG" ] && [ -n "${INFISICAL_CLIENT_ID:-}" ] && [ -n "${INFISICAL_CLIENT_SECRET:-}" ] && command -v infisical >/dev/null 2>&1; then
  _T="$(infisical login --method=universal-auth --client-id="$INFISICAL_CLIENT_ID" --client-secret="$INFISICAL_CLIENT_SECRET" --silent --plain 2>/dev/null || true)"
  [ -n "$_T" ] && _PKG="$(INFISICAL_TOKEN="$_T" infisical secrets get NPM_READ_TOKEN --projectId="${INFISICAL_PROJECT_ID:-<infisical-project-id>}" --path=/infrastructure/npm --env=production --plain --silent 2>/dev/null || true)"
  unset _T
fi
if [ -n "$_PKG" ]; then
  { grep -v '^//registry.npmjs.org/:_authToken=' "$HOME/.npmrc" 2>/dev/null || true; printf '//registry.npmjs.org/:_authToken=%s\n' "$_PKG"; } > "$HOME/.npmrc.tmp" \
    && mv "$HOME/.npmrc.tmp" "$HOME/.npmrc" && chmod 600 "$HOME/.npmrc"
  echo "npm read token written to ~/.npmrc."
else
  echo "WARNING: no npm read token (NODE_AUTH_TOKEN unset and Infisical lookup failed); @bokendell/* installs will 401." >&2
fi

echo "start.sh complete."
