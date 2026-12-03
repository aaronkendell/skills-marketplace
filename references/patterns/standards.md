# Standards: every rule has a check, every check has a planted violation

> The method golf runs, for any repo. The engine is `@bokendell/standards` (core); the repo owns
> its entries, rules, lanes and data. A new repo gets it wired by `dev:new-repo`.

## The registry

`docs/standards.yaml` lists every standard the repo enforces. One entry per standard:

```yaml
version: 1
fixtureGaps: 0          # exact count of active entries with `fixture: none`; only goes down
standards:
  - id: no-console                      # kebab-case, unique
    rule: "App code logs through the logger, never console."   # the rule in one line
    enforcement: lint                   # the rung (below)
    ruleId: "oxlint:eslint/no-console"  # <tool>:<name>
    fixture: "docs/standards/fixtures/lint/eslint--no-console.ts"  # the planted violation
    severity: error                     # error | warn | off
    ratchet: none                       # none | shrink-only | warn-list
    # optional: status: proposed, gap: "<why no fixture>", eval, ledger: YYYY-MM-DD, note
```

## Two namespaces

A registry lists the shared rules a repo turns on beside its own:

- `shared:<preset>/<rule>`: a preset rule from `@bokendell/standards`, configured in the repo's
  `standards.config.ts` (`presets`). Its fixture is `shared`.
- `<repo>:<module>[/<rule>]`: a rule the repo wrote under its own `__arch__/`. Its fixture is the
  module's planted `*.rules.test.ts`.

`standards seed` adds an entry for every enabled rule the registry lacks; `standards check` fails on
an enabled rule with no entry and on a `shared:` entry for a preset the repo has not turned on.

## Presets

| Preset | Rules | The repo passes |
|---|---|---|
| `hygiene` | aux-file-needs-primary, main-file-declarations, container-naming | main-file kinds, entry paths |
| `comments` | comment-budget | pragmas, keeps; baseline starts at zero (`standards guard --update`) |
| `docs` | dead-link, dead-path, missing-script, banned-vendor | banned vendors |
| `design-scale` | radius, colour, shadow, type, motion, opacity, spacing from tokens; no outlined button | corner kinds, opacity steps, painting paths, skips, button files |
| `copy` | trailing-period, no-semicolon, banned-words | copy props, copy tables, retired words |
| `tests` | no-infra-module-mock, no-partial-workspace-mock | infra and workspace module patterns |

The defaults (`hygiene`, `comments`, `docs`, `tests`) need no vocabulary. A repo with UI adds
`design-scale` and `copy`. `standards guard` runs every enabled preset in one lane.

## Promotion: a repo rule becomes a preset

A rule starts in the repo that needs it. It graduates when a second repo would want it and the repo
names in it can become config.

1. **Name the vocabulary.** List every repo path, package name, word list and threshold the rule
   reads. Each becomes an option with a neutral default (or none, when the rule is meaningless
   without it). If a name cannot become config, the rule encodes the domain: it stays in the repo.
2. **Move the rule and its planted test together** into `@bokendell/standards` (`src/packages/presets/<preset>.ts`
   and its `.test.ts`). The planted cases move unchanged, run against a config shaped like the
   source repo's, plus one case per new option. A rule with no planted test does not move.
3. **Add it to a preset** (`PRESET_RULES`), or start a new preset when it fits none. Document its
   options in the package README.
4. **Switch the source repo**: its `__arch__/<rule>/` keeps only what is still its own. Either it
   turns the preset on and its entries change from `<repo>:<rule>` to `shared:<preset>/<rule>`
   (fixture `shared`), or it keeps a short local guard that calls the shared function with its
   config under its own prefix (useful while its baseline or exceptions are large). Delete the
   repo's copy of the rule in the same change; never keep two.
5. **Release**: a changeset (minor) in core; other repos opt in by adding the preset to their config
   and running `standards seed`.

## What the check refuses

`standards check` (or the repo's own wrapper) fails when:

- an entry names a rule that does not exist, or sits on the wrong rung;
- a fixture is missing, or a lint fixture does not raise its rule;
- a rule exists with no entry: every enabled preset rule, every swarm arch rule, every repo
  `__arch__` rule module and sub-rule, every enabled oxlint rule, every pre-push lane;
- a guard test (`*.guard.test.ts`, `*.rules.test.ts`) is not pointed at by any entry;
- `fixtureGaps` is not the exact count (lower it when you plant one; never raise it).

## The rungs, cheapest first

Pick the cheapest rung that can enforce the standard.

| Rung | `ruleId` | Fixture |
|---|---|---|
| `arch` (shared) | `shared:<preset>/<rule>`: a preset rule the repo turns on | `shared`: the planted test ships in `@bokendell/standards` |
| `type` | `tsc:<Symbol>`: a branded type or proof | a `*.test-d.ts` whose `expectTypeOf` assertions `check-types` compiles |
| `arch` | `swarm:<id>` (cross-repo, in swarm) or `<repo>:<module>[/<rule>]` (the repo's `__arch__`) | the module's planted `<module>.rules.test.ts` |
| `lint` | `oxlint:<plugin>/<rule>`, `effect-ls:<diagnostic>` | a file under `docs/standards/fixtures/lint/` that must raise exactly this rule |
| `gate` | `lefthook:<job>`: a pre-push lane | the lane's own planted test, or `none` with a `gap` |
| `skill-eval` | `skill:<name>`: judgement a machine cannot decide | `eval` names the eval it runs |

## A repo rule: three files

Under `<package>/src/__arch__/<rule>/`:

1. `<rule>.rules.ts`: pure. Takes `{ path, source }[]`, returns `Finding[]`. Declares its rule ids
   as a `type <Name>Rule = "a" | "b"` union (the registry reads it).
2. `<rule>.rules.test.ts`: the planted violations. Each sub-rule fires on a planted case and stays
   quiet on the allowed form. This is the registry fixture.
3. `<rule>.guard.test.ts`: runs the rule over the repo with `createRepoScanner` from
   `@bokendell/standards/guard` and expects no findings. It runs in the vitest `guard` project.

A shared rule is a preset (above): its planted test lives in core, and the repo turns it on with
config. A repo may also call a preset's rule from its own guard with its own config and prefix
(`@bokendell/standards/rules/<preset>`), as golf does while its baselines are large.

## Ratchets

A ratchet lets a rule land before the code is clean, then forces it clean over time.

- **shrink-only baseline**: a generated JSON of per-file counts (`overBaseline`, `baselineOf`). A
  file never grows past its entry; a new file gets a small allowance. Regenerate only downward.
- **exception list**: a reviewed list of paths that may break a rule (`exceptionListDrift`). An
  entry that no longer breaks it must be removed; a new violator is never added. Fix the file.
- **warn-list**: error everywhere except a listed remainder that warns.

Never turn a rule `off` to land a change. Fix the code, or add an exception with its reason in
review.

## The gate

One command is the proof a change is sound: `pnpm gate` (golf) or `standards gate`. It forces
lefthook's pre-push lanes (lefthook skips every job on an already-pushed head and exits 0, the
vacuous pass), counts the evidence each lane writes, and refuses a run that verified nothing.
`gate --self-test` proves the refusals on a scratch repo; it is a lane itself.

- Every pre-push lane writes evidence and has a registry entry.
- Heavy lanes (tests, type-check, type-aware lint, knip) run through the heavy-slot lock
  (`gate-lock.sh`, two slots).
- lefthook.yml is generated from a typed source (`renderLefthookYaml`) and checked for drift.
- `--full` bypasses caches and must leave each full-mode lane's evidence line.

## Comments

Comments only shrink (`comment-budget`). Kept without counting: TSDoc on exports, decision
pointers, comments with a link, generated and licence headers, tool directives, and the repo's
pragmas (`shortcut: <limit>, <ticket>` everywhere). The purge method is the `dev:delete-comments`
skill.
