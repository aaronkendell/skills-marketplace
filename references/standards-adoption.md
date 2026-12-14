# Adopting the shared standards: hive, portfolio, swarm

> Which presets fit each existing repo, and what to wire. Nothing here has been applied yet: each
> repo adopts in its own change. The method is `patterns/standards.md`; the engine is
> `@bokendell/standards` (core). A new repo gets all of it from `dev:new-repo`.

## The same first steps in every repo

1. Add `@bokendell/standards` and `@bokendell/configs` (0.3.0 or later) to the catalog.
2. Write `standards.config.ts` with `localPrefix` (the repo's short name) and the presets below.
3. `pnpm exec standards guard --update` once: it writes `.standards/comment-budget.json` at today's
   counts, so the budget starts where the repo is and only goes down.
4. Copy `docs/standards.yaml`'s header from the new-repo template, run `pnpm exec standards seed`,
   then `pnpm exec standards check`. Write the seeded `rule` lines in the repo's words over time.
5. Add three lefthook lanes: `standards` (`standards check`), `guard` (`standards guard`),
   `gate-self-test` (`standards gate --self-test`), plus the `gate-evidence` job and a
   `"gate": "standards gate"` script. Every heavy lane runs through `gate-lock.sh`.
6. Add the docs layout where missing: `docs/MAP.md` (retrieval contract), `docs/GLOSSARY.md`,
   `docs/decisions/TEMPLATE.md` (templates in `dev:new-repo`). Fix what the `docs` preset reports.
7. AGENTS.md opens with the flowstate line.

## hive

Hono API, Next.js app, Discord bot, workers; Awilix; Biome for lint; has `packages/tokens` and
`packages/ui`; 10 test files module-mock `@bokendell/*`.

| Preset | Fit | Config |
|---|---|---|
| hygiene | yes | default kinds; add `mainEntries` for its script entries |
| comments | yes | `pragmas: ["shortcut"]` |
| docs | yes | `bannedVendors`: what hive removed (check its AGENTS.md) |
| tests | yes, expect findings | `infraModules` for the infra packages, `workspaceModules: /^@bokendell\/hive-/`; the 10 module-mocking files are the first fixes |
| design-scale | after the token source names corner kinds and opacity steps | its kinds, steps, `apps/app` and `packages/ui` as painting paths |
| copy | yes, for `apps/app` and the Discord bot's replies | copy props, copy tables, retired words if any |

Also: move lint from Biome to oxlint with `@bokendell/configs/oxlint/strict` (Biome stays for CSS and
JSON), and oxfmt with `@bokendell/configs/oxfmt`. That is a larger change: land it before seeding
the lint entries, or the seed lists only Biome's absence.

## portfolio

Hono API, Next.js app, Refine admin, CLI; already runs oxlint (with a Biome pass) and has a
`tsconfig.effect.json`; `packages/tokens`, `packages/ui`, `packages/og`; 7 test files module-mock
`@bokendell/*`. Its `lefthook.yml` defines no named pre-push jobs today.

| Preset | Fit | Config |
|---|---|---|
| hygiene | yes | default kinds |
| comments | yes | `pragmas: ["shortcut"]` |
| docs | yes | its removed vendors; the migration docs under `docs/` are records: exclude them from MAP's rows |
| tests | yes | `workspaceModules: /^@bokendell\/portfolio-/` |
| design-scale | yes (it has a token package) | kinds and steps from `packages/tokens`, `apps/app`, `apps/admin`, `packages/ui`, `packages/og` paint |
| copy | yes | copy props and tables |

Also: replace its oxlint config with the strict base (expect findings; ratchet with overrides by
path, never by turning a rule off), and write named pre-push lanes before seeding.

## swarm

The `swarm` CLI (trpc-cli), `swarm-api`, desktop and design apps, DDD domains; Biome for lint;
`packages/tokens`, `packages/ui`; 14 test files module-mock `@bokendell/*`. Swarm owns the
cross-repo arch rules (`swarm check arch`); those stay in swarm and appear in every registry as
`swarm:<id>`.

| Preset | Fit | Config |
|---|---|---|
| hygiene | yes | default kinds |
| comments | yes | `pragmas: ["shortcut"]` |
| docs | yes | its removed vendors |
| tests | yes, expect findings | `workspaceModules: /^@bokendell\/swarm-/` |
| design-scale | for `apps/desktop` and `apps/design` once its tokens name kinds and steps | its kinds, steps, painting paths |
| copy | CLI output is not copy in the preset's sense; desktop UI is | the desktop app's copy props |

In swarm's own registry, its arch rules' entries point at their planted tests by repo path
(`<prefix>:` entries are for `__arch__` rules; swarm's rules are reached as `swarm:<id>` with
`fixture` the rule's test path in this repo).

## Follow-ups outside these repos

- **swarm `scaffold new-app`** (`apps/cli/src/packages/scaffold/handlers/new-app.handler.ts`) still
  copies a GitHub template repo that is gone and prints the old next steps. It should create an empty
  repo and tell the user to run `dev:new-repo` in it (the root boilerplate is the skill's
  `templates/root/`).
- Golf runs the shared rules through its own guards with its `golf:` prefix today (configs from the
  shared factories). Switching those entries to `shared:` presets is a later, mechanical change.
