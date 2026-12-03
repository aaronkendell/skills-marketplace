# AGENTS.md — <Product> (`<org>/<repo>`)

The instructions for every coding agent in this repo. `CLAUDE.md` is a one-line `@AGENTS.md` shim.

Work in flowstate mode (/flowstate). This file's rules win where they are more specific.

<One paragraph: what the product is, what the repo is called, its apps and what each runs on.>

## Where to look

- `docs/MAP.md`: the retrieval contract. Read it before non-trivial work; load only what its task
  table names.
- `docs/standards.yaml`: every rule this repo enforces, the check that enforces it and the planted
  violation that proves the check fires (`pnpm check:standards`).
- `docs/GLOSSARY.md`: the domain words and where each lives in code.
- `<source of truth for routes, errors, env vars>`: link it; never copy it into a doc.

## Daily workflow

```bash
pnpm install
pnpm check-types · pnpm test
pnpm gate                   # the one run you may cite as proof a change is sound
```

- **Verify with `pnpm gate`, never `lefthook run pre-push`.** On an already-pushed head lefthook
  skips every job and exits 0; the gate forces the jobs and fails if none ran.
- **Every standard is in `docs/standards.yaml`**: a new arch rule, oxlint rule or lane with no entry
  fails `pnpm check:standards`.
- **Docs point at sources of truth.** Never copy routes, error codes, env vars or counts into a doc;
  link the source. `pnpm guard` (the `docs` preset) fails on a dead link or path, a missing script
  or a banned vendor.
- **Comments only shrink** (the `comments` preset). The purge method is the `dev:delete-comments`
  skill; after a purge, `pnpm exec standards guard --update` rewrites the baseline downward.
- Format with `pnpm format` (oxfmt). Lint with `pnpm lint` (oxlint). Biome lints CSS and JSON only.
- Use `--no-verify` on commits and pushes; the gate and CI run the checks.

## Targets

Each line states what to do; the id in parentheses is its entry in `docs/standards.yaml`.

- <A rule this repo holds, in one line> (`<standard-id>`).
