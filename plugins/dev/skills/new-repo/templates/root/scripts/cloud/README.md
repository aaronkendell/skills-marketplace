# scripts/cloud — cloud VM bootstrap (Claude Code cloud sessions)

Fleet standard: every repo boots its cloud VM from these files. The SessionStart hook in
`.claude/settings.json` runs `claude-session.sh` on every session start or resume (cloud only).

| File | Runs | Does |
| --- | --- | --- |
| `claude-session.sh` | SessionStart hook (every session) | Node 24, pnpm, infisical and cloudflared CLIs, then `install.sh`, then `start.sh` |
| `install.sh` | from `claude-session.sh` | npmjs auth (`NPM_READ_TOKEN`) from the Infisical identity, `pnpm install --frozen-lockfile` |
| `start.sh` | from `claude-session.sh` | `.env.workspace`, the Infisical identity file; a DB repo adds Postgres, migrations and Redis |

Env vars: `INFISICAL_CLIENT_ID`, `INFISICAL_CLIENT_SECRET` (the app's identity), or the per-repo
`INFISICAL_CLIENT_ID_APP` / `INFISICAL_CLIENT_SECRET_APP` so one environment can serve every repo.
`NODE_AUTH_TOKEN` is optional: `start.sh` resolves `NPM_READ_TOKEN` from Infisical
(`/infrastructure/npm`, env `production`) on every boot and writes it into `~/.npmrc`. A DB repo
also sets `CLOUD_PG_IMAGE` and allows `nodejs.org`, `app.infisical.com`, `*.trycloudflare.com` and
`*.argotunnel.com` on the network. Never set `CI=1` globally.

How to use the VM (which services per task, tunnels, secrets, lifecycle): the marketplace
`dev:cloud-agent` skill, and the repo's own cloud-agent skill once it has one.
