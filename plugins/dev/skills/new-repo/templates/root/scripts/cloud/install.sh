#!/usr/bin/env bash
# Repository bootstrap for cloud sessions. Idempotent: safe to run repeatedly.
#
# Runs after the source is checked out (once per build, cached into the
# environment snapshot). Installs JS dependencies only — no dev servers, no
# migrations, no tests here.
set -euo pipefail

# Ensure the pinned Node baked into the base environment (/usr/local) wins over
# any daemon-provided node earlier on PATH — the repo enforces engine-strict
# >= 24.16.0, so an older Node would fail the install.
export PATH="/usr/local/bin:${PATH}"

# Skip the root `prepare` script's `lefthook install` (guarded by $CI) for this
# install only: a cloud VM needs no git hooks (the gate and CI run the checks).
export CI=1

cd "$(git rev-parse --show-toplevel 2>/dev/null || echo /workspace)"

echo "node $(node --version) / pnpm $(pnpm --version)"

# --- npmjs auth for the private @bokendell/* scope ---------------------------
# Preferred: a NODE_AUTH_TOKEN secret (an npmjs read token for @bokendell).
# Fallback: pull NPM_READ_TOKEN from Infisical using the machine identity, so
# the only long-lived credentials on the VM are the Infisical client id/secret.
if [ -z "${NODE_AUTH_TOKEN:-}" ] && [ -n "${INFISICAL_CLIENT_ID:-}" ] && [ -n "${INFISICAL_CLIENT_SECRET:-}" ]; then
  echo "NODE_AUTH_TOKEN not set — fetching npm read token from Infisical…"
  PROJECT_ID="${INFISICAL_PROJECT_ID:-<infisical-project-id>}"
  _INFISICAL_TOKEN="$(infisical login --method=universal-auth \
    --client-id="$INFISICAL_CLIENT_ID" \
    --client-secret="$INFISICAL_CLIENT_SECRET" \
    --silent --plain)"
  NODE_AUTH_TOKEN="$(INFISICAL_TOKEN="$_INFISICAL_TOKEN" infisical secrets get NPM_READ_TOKEN \
    --projectId="$PROJECT_ID" --path=/infrastructure/npm --env=production \
    --plain --silent)"
  export NODE_AUTH_TOKEN
  unset _INFISICAL_TOKEN
fi

# User-level ~/.npmrc:
#  - registry auth as a ${VAR} reference (never the literal token) so nothing
#    sensitive is baked into the snapshot; pnpm expands it at run time.
#  - verify-deps-before-run=false: pnpm 11 otherwise runs a pre-script deps check
#    that fires the root `prepare` (lefthook install), which errors under the
#    agent's core.hooksPath override and breaks `pnpm <app> dev` / test commands.
{
  [ -n "${NODE_AUTH_TOKEN:-}" ] && printf '//registry.npmjs.org/:_authToken=${NODE_AUTH_TOKEN}\n'
  printf 'verify-deps-before-run=false\n'
} > "$HOME/.npmrc"
if [ -z "${NODE_AUTH_TOKEN:-}" ]; then
  echo "WARNING: no NODE_AUTH_TOKEN and no Infisical identity — @bokendell/* packages will 401/403." >&2
fi

# Install dependencies exactly as locked. --frozen-lockfile fails if the
# lockfile is out of date rather than silently mutating it.
pnpm install --frozen-lockfile

echo "install.sh complete."
