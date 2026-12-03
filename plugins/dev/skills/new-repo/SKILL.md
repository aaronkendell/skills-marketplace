---
name: new-repo
description: >
  Build a new app repo, or bring an existing one up, to golf's engineering setup: AGENTS.md, the
  docs layout (MAP.md, GLOSSARY, decision template), docs/standards.yaml with its check, the
  `__arch__` guard rules, oxlint and oxfmt from the shared configs, the gate, the token pipeline
  with the design-scale and contrast checks, and the comment budget. Use when the user says
  "new app", "new repo", "scaffold", "bootstrap <name>", "set this repo up like golf", or asks
  what a new repo needs. Covers the repo side; `dev:app-provision` covers vendors.
---

# New repo, golf-grade

The setup is shared packages plus a few files the repo owns. Nothing here is copied from golf: the
engine comes from `@bokendell/*` and the method from this marketplace; the repo writes only its
own data (its name, its rules, its tokens, its words).

| Piece | Comes from | The repo writes |
|---|---|---|
| Lint and format | `@bokendell/configs/oxlint/strict`, `@bokendell/configs/oxfmt` | a 5-line `oxlint.config.ts`, a 3-line `oxfmt.config.ts` |
| Standards registry and check | `@bokendell/standards` (`standards check`) | `docs/standards.yaml`, `standards.config.ts` |
| Repo rules (`__arch__`) | `@bokendell/standards/guard` | each rule's three files |
| Comment budget | `@bokendell/standards/rules/comment-budget` | its pragmas, the guard and the baseline |
| Docs check | `@bokendell/standards` (`standards docs`) | its banned vendors |
| Gate | `@bokendell/standards` (`standards gate`, `gate-lock.sh`) | `lefthook.yml` lanes, `pnpm gate` |
| Tokens and design rules | `@bokendell/tokens` (`generate`, `rules`, `contrast`, `drift`) | `theme-source.ts`, the design-scale config |
| Working style | `/flowstate` | one line in AGENTS.md |
| Method docs | `references/patterns/standards.md`, `references/patterns/docs-layout.md` | nothing |

Templates for every file the repo writes are in this skill's `templates/` folder. Resolve it with
`ls -d ~/.claude/plugins/cache/*/dev/*/skills/new-repo/templates | sort -V | tail -1`. Replace every
`<placeholder>`; leave none behind.

## 1. Root boilerplate

```bash
gh repo create <org>/<app> --template <org>/project-template --private
cd ~/repos/<workspace> && git clone git@github.com:<org>/<app>.git && cd <app>
```

project-template holds only root boilerplate (git, npm and node config, renovate, CI callers, cloud
session scripts). Everything else comes from the steps below. For an existing repo, skip this step.

## 2. Workspace, catalog, packages

- `pnpm-workspace.yaml` with a catalog. Every `@bokendell/*` dependency is `catalog:`, never pinned
  per package and never `workspace:*` across repos.
- Add to the catalog and the root `devDependencies`: `@bokendell/configs`, `@bokendell/standards`,
  `@bokendell/tokens` (when the repo has UI), `oxlint`, `oxlint-tsgolint`, `oxfmt` (pinned exactly
  while it is beta), `lefthook`, `turbo`, `vitest`, `typescript`.
- Root scripts:

```json
"lint": "oxlint --type-aware",
"format": "oxfmt",
"format:check": "oxfmt --check",
"check:standards": "standards check",
"check:docs": "standards docs",
"gate": "standards gate",
"gate:self-test": "standards gate --self-test",
"test:guard": "vitest run --project=guard"
```

## 3. `bokendell.config.ts` and project config

Typed via `defineProject`; swarm loads it through jiti. Import the project config with a relative
path, not the package subpath (jiti's `require.resolve` cannot follow a `.ts` subpath export).

- **`infisical.projectId` is mandatory**: the real UUID, not the slug. Without it the SDK falls back
  to core's hardcoded project and the app silently reads another app's secrets. `swarm check config`
  is the only thing that catches it. The slug is a repo variable, never a GitHub secret (a masked
  value empties every deploy matrix that contains it). See `references/patterns/infisical.md`.
- `packages/config/src/project.config.ts` declares `dev_tunnel` explicitly
  (`{ id, dns: "wildcard" }`) and the app's own dev zone.

## 4. AGENTS.md and CLAUDE.md

Copy `templates/AGENTS.md` and `templates/CLAUDE.md`. AGENTS.md opens with the flowstate line,
then the product in one paragraph, Where to look, Daily workflow and Targets. Domain rules go in
Targets as they are added, each with its `docs/standards.yaml` id. Never copy flowstate's text in.

## 5. Docs layout

Copy `templates/docs/` (MAP.md, GLOSSARY.md, decisions/TEMPLATE.md, standards.yaml). Fill the
GLOSSARY's first area with the product's core nouns before writing domain code. The method is
`references/patterns/docs-layout.md`.

## 6. Lint and format

Copy `templates/oxlint.config.ts` and `templates/oxfmt.config.ts`; append the repo's own ignores,
restricted imports and overrides. Biome stays only for CSS and JSON (`@bokendell/configs/biome`,
formatter off for code).

## 7. The guard project and the repo's first rules

- A vitest project named `guard` that includes `**/__arch__/**/*.test.ts`.
- Copy `templates/__arch__/comment-budget/` into the domain or core package's `src/__arch__/`. Run
  the guard once with `vitest -u` to write the baseline, then commit it: it only goes down.
- With UI: copy `templates/__arch__/design-scale/` into the UI package's `src/__arch__/` and point
  its imports at the repo's tokens (`radius`, `opacity`) and its painting paths.
- Every new rule is three files (pure rules, planted test, guard). See
  `references/patterns/standards.md`.

## 8. Tokens (repos with UI)

- `packages/tokens/src/theme-source.ts`: the values. Generate the CSS and `DESIGN.md` with
  `@bokendell/tokens` (`buildTokenCSS`, `buildNativeTokens`, `buildDesignMd`); never hand-write
  either. `buildDesignMd` reads `packages/ui/HARD-RULES.md`'s `### <n>. <RULE>` headings.
- `tokens:check` compares every generated file with what the generator writes now
  (`staleOutputs` from `@bokendell/tokens/drift`) and is a pre-push lane. A guard nothing runs is not
  a guard.
- A `contrast` lane: the theme's text/surface pairs clear WCAG AA in both themes, and status tones
  read apart (`contrastFailures`, `collisionFailures` from `@bokendell/tokens/contrast`).
- The design pack lives in the repo: `.claude/skills/design/SKILL.md` (brand, primitives, law). The
  method is `dev:design`. Never create an `<app>-design-studio` skill in the marketplace.

## 9. The gate

- Copy `templates/lefthook.yml` and `templates/standards.config.ts`. Set `localPrefix` (the
  repo's short name, used in `ruleId`s), the default base branch, banned vendors and heavy jobs.
- Once the lanes outgrow a screenful, generate lefthook.yml from a typed source with
  `renderLefthookYaml` (`@bokendell/standards/gate/lefthook`) and add a drift check.
- Every pre-push lane needs a `docs/standards.yaml` entry (`lefthook:<name>`).

## 10. Fill the registry until the check passes

```bash
pnpm install
pnpm exec standards check
```

The check lists every rule with no entry: each enabled oxlint rule, each `__arch__` rule and sub-rule,
each lane. Add an entry per line it prints. Golf's registry (`golf/docs/standards.yaml`, the lint
section) has an entry and a planted fixture for every rule in the strict oxlint base; take the
entries and fixtures you need from there. Lower `fixtureGaps` as fixtures land; never raise it.

## 11. Deployables

- `.cicd.yml` per deployable: `project-slug` is this app's Infisical project, never the template's
  placeholder.
- A connect-mode worker on Fly: `auto_stop_machines = "off"`, `[[restart]] policy = "always"` (an
  array of tables). Do not set `min_machines_running` with auto-stop off: it is inert. Run
  `flyctl config validate` before pushing a fly.toml.

## 12. Verify

```bash
pnpm format && pnpm lint && pnpm check-types && pnpm test
pnpm gate --self-test
pnpm gate
./swarm check config
```

## Done when

- [ ] `pnpm gate` is green and `pnpm gate --self-test` passes
- [ ] `standards check` and `standards docs` pass
- [ ] AGENTS.md opens with the flowstate line; MAP.md, GLOSSARY.md and decisions/TEMPLATE.md exist
- [ ] the comment-budget baseline is committed
- [ ] with UI: tokens, DESIGN.md, `tokens:check`, `contrast` and design-scale run in the gate
- [ ] `swarm check config` exits 0; no template placeholder is left in any file

Then run `dev:app-provision` for vendors.
