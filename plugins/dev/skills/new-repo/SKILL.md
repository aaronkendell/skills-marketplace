---
name: new-repo
description: >
  Build a new app repo, or bring an existing one up, to golf's engineering setup: AGENTS.md, the
  docs layout (MAP.md, GLOSSARY, decision template), docs/standards.yaml with its check, the
  `__arch__` guard rules, oxlint and oxfmt from the shared configs, the gate, the token pipeline
  with the contrast and drift checks, and the shared rule presets (hygiene, comments, docs,
  design-scale, copy, tests). Use when the user says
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
| Standards registry and check | `@bokendell/standards` (`standards seed`, `standards check`) | `docs/standards.yaml`, `standards.config.ts` |
| Shared rule presets | `@bokendell/standards` (`standards guard`): hygiene, comments, docs, design-scale, copy, tests | which presets are on, and each one's config |
| Repo rules (`__arch__`) | `@bokendell/standards/guard` | each rule's three files, when the repo has its own rules |
| Gate | `@bokendell/standards` (`standards gate`, `gate-lock.sh`) | `lefthook.yml` lanes, `pnpm gate` |
| Tokens | `@bokendell/tokens` (`generate`, `contrast`, `drift`) | `theme-source.ts` |
| Working style | `/flowstate` | one line in AGENTS.md |
| Method docs | `references/patterns/standards.md`, `references/patterns/docs-layout.md` | nothing |

Templates for every file the repo writes are in this skill's `templates/` folder:
`TEMPLATES=$(ls -d ~/.claude/plugins/cache/*/dev/*/skills/new-repo/templates | sort -V | tail -1)`.
Replace every `<placeholder>`; leave none behind.

## 1. Root boilerplate

```bash
cd ~/repos/<workspace> && gh repo create <org>/<app> --private --clone && cd <app>
cp -R "$TEMPLATES/root/." .
```

`templates/root/` is the root boilerplate: git, npm and node config, renovate, the CI callers, the
cloud session scripts (`scripts/cloud/`, run by `.claude/settings.json`), the `bo` shim and its
`.superset` hooks, and `provision.json` plus `packages/infra/` for `dev:app-provision`. Replace
`<app>`, `<org>` and `<infisical-project-id>`. For an existing repo, copy only what it lacks.

## 2. Workspace, catalog, packages

- `pnpm-workspace.yaml` with a catalog. Every `@bokendell/*` dependency is `catalog:`, never pinned
  per package and never `workspace:*` across repos.
- `packages: ['apps/*', 'packages/*', '!packages/infra']`: `packages/infra` is its own pnpm project.
- Add to the catalog and the root `devDependencies`: `@bokendell/configs`, `@bokendell/standards`,
  `@bokendell/cli` (the `bo` CLI), `@bokendell/tokens` (when the repo has UI), `oxlint`,
  `oxlint-tsgolint`, `oxfmt` (pinned exactly while it is beta), `lefthook`, `turbo`, `vitest`,
  `typescript`.
- The root `package.json` is `"type": "module"` with `engines.node` `>=24.16.0` (the CLI imports
  `standards.config.ts` and `oxlint.config.ts` natively on Node 24) and a pnpm 10
  `packageManager`. A `turbo.json` with `check-types` and `test` tasks.
- Root scripts:

```json
"bo": "bo",
"prepare": "[ -n \"$CI$GITHUB_ACTIONS\" ] || lefthook install",
"lint": "oxlint --type-aware",
"format": "oxfmt",
"format:check": "oxfmt --check",
"check:standards": "standards check",
"guard": "standards guard",
"gate": "standards gate",
"gate:self-test": "standards gate --self-test",
"check-types": "turbo run check-types",
"test": "turbo run test"
```

## 3. `bokendell.config.ts` and project config

Typed via `defineProject`; swarm loads it through jiti. Import the project config with a relative
path, not the package subpath (jiti's `require.resolve` cannot follow a `.ts` subpath export).

- **`infisical.projectId` is mandatory**: the real UUID, not the slug. Without it the SDK falls back
  to core's hardcoded project and the app silently reads another app's secrets. `bo check config`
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
restricted imports and overrides. The oxlint config ignores `packages/infra`: type-aware lint cannot
resolve its types, which install only in its own pnpm project. Biome stays only for CSS and JSON (`@bokendell/configs/biome`,
formatter off for code).

## 7. Rule presets

Copy `templates/standards.config.ts`. It turns on the default presets, which need no vocabulary:
`hygiene`, `comments`, `docs` and `tests` (set the repo's workspace package pattern). A repo with UI
adds:

- `design-scale`: its corner kinds and opacity steps (read them from the token source), the paths
  that paint, the labs and drawings to skip, its button files;
- `copy`: its copy props and copy tables, and its retired words when it has any.

`standards guard` runs every enabled preset. Start the comment budget at zero with
`pnpm exec standards guard --update` (it writes `.standards/comment-budget.json`; commit it; it only
goes down). The presets and their options are in `@bokendell/standards`'s README.

The repo's own rules come later, as three files under `<package>/src/__arch__/<rule>/` (pure rules,
planted test, guard) in a vitest project named `guard`, registered as `<prefix>:<rule>`. See
`references/patterns/standards.md`, which also says how a repo rule graduates to a preset.

## 8. Tokens (repos with UI)

- `packages/tokens/src/theme-source.ts`: the values. Generate the CSS and `DESIGN.md` with
  `@bokendell/tokens` (`buildTokenCSS`, `buildNativeTokens`, `buildDesignMd`); never hand-write
  either. `buildDesignMd` reads `packages/ui/HARD-RULES.md`'s `### <n>. <RULE>` headings.
- `tokens:check` compares every generated file with what the generator writes now
  (`staleOutputs` from `@bokendell/tokens/drift`) and is a pre-push lane. A guard nothing runs is not
  a guard.
- A `contrast` lane: the theme's text/surface pairs clear WCAG AA in both themes, and status tones
  read apart (`contrastFailures`, `collisionFailures` from `@bokendell/tokens/contrast`).
- Turn on the `design-scale` and `copy` presets (step 7).
- The design pack lives in the repo: `.claude/skills/design/SKILL.md` (brand, primitives, law). The
  method is `dev:design`. Never create an `<app>-design-studio` skill in the marketplace.

## 9. The gate

- Copy `templates/lefthook.yml` and `templates/standards.config.ts`. Set `localPrefix` (the
  repo's short name, used in `ruleId`s), the default base branch, banned vendors and heavy jobs.
- Once the lanes outgrow a screenful, generate lefthook.yml from a typed source with
  `renderLefthookYaml` (`@bokendell/standards/gate/lefthook`) and add a drift check.
- Every pre-push lane needs a `docs/standards.yaml` entry (`lefthook:<name>`).

## 10. Seed the registry, then check

```bash
pnpm install
pnpm exec standards seed     # an entry for every enabled preset rule, swarm rule, oxlint rule and lane
pnpm exec standards check
```

`seed` writes enabled preset rules as `shared:<preset>/<rule>` with fixture `shared` (their planted
tests ship in the package), and swarm rules, lint rules and lanes with `fixture: none` and a gap.
Then write each entry's `rule` line in the repo's words, plant lint fixtures under
`docs/standards/fixtures/lint/` (golf's registry has one for every rule of the strict base), and
lower `fixtureGaps` as they land; it never goes up.

## 11. Deployables

- App and test images push to fly and `registry.bokendell.com`, not ghcr.
- `.cicd.yml` per deployable: `project-slug` is this app's Infisical project, never the template's
  placeholder.
- A connect-mode worker on Fly: `auto_stop_machines = "off"`, `[[restart]] policy = "always"` (an
  array of tables). Do not set `min_machines_running` with auto-stop off: it is inert. Run
  `flyctl config validate` before pushing a fly.toml.

## 12. Verify

```bash
pnpm format && pnpm lint && pnpm check-types && pnpm test
pnpm guard
pnpm gate --self-test
pnpm gate
./bo check config
```

## Done when

- [ ] `pnpm gate` is green and `pnpm gate --self-test` passes
- [ ] `standards check` and `standards docs` pass
- [ ] AGENTS.md opens with the flowstate line; MAP.md, GLOSSARY.md and decisions/TEMPLATE.md exist
- [ ] `standards guard` passes with the default presets on; the comment baseline is committed
- [ ] with UI: tokens, DESIGN.md, `tokens:check` and `contrast` run in the gate; `design-scale` and `copy` are on
- [ ] `bo check config` exits 0; no template placeholder is left in any file

Then run `dev:app-provision` for vendors.

## This skill's own test

`scripts/e2e.sh [tarball-dir]` runs steps 1, 2, 4–7, 9, 10 and 12 in a throwaway repo under
`$TMPDIR` (with the unpublished core packages from `tarball-dir` when given) and
fails unless `standards seed`, `check`, `guard`, `gate --self-test` and `gate` (plain and `--full`,
with a real change in the tree) all pass. Run it after changing the templates or the shared packages.
