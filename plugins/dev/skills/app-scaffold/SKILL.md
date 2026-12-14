---
name: app-scaffold
description: >
  Compatibility alias for the name people still type. Standing up a new app repo is now
  `dev:new-repo`, which builds golf's full setup from the shared packages; this file only
  redirects. Use dev:new-repo for "new app", "scaffold an app", "bootstrap <name>".
---

# app-scaffold → use `dev:new-repo`

This skill no longer carries the scaffold steps. It exists so the remembered name still resolves.

**Where the content went:**

| What | Where |
|---|---|
| Repo setup: workspace, configs, AGENTS.md, docs, standards, gate, tokens, design pack, deploy config | `dev:new-repo` |
| Vendors: Cloudflare, Infisical, Neon, Fly, Sentry | `dev:app-provision` |
| Root boilerplate | `dev:new-repo` (`templates/root/`) |

**Why it moved.** The old scaffold copied a static template and stopped there. A new repo now
starts from the shared packages (`@bokendell/configs`, `@bokendell/standards`, `@bokendell/tokens`)
and the method docs, so it builds the way golf does from the first commit and picks up fixes on
the next install.
