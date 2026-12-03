---
status: current
verified: YYYY-MM-DD
---

# Docs Map

> Retrieval contract. Read this first; load other docs only when a row below says to.
> Ownership rows are machine-parsed: backticked glob cell + backticked repo-root-relative doc cell,
> two cells only.

## Folder layout

| Folder | Holds | Load it |
|--------|-------|---------|
| `docs/decisions/` | Numbered decision records, append-only; `TEMPLATE.md` says when to write one | For "why was X chosen"; never edit a past record |
| `docs/GLOSSARY.md` | The domain words and where each lives in code | Before naming anything in a domain, or when a term is unclear |

Add a row when you add a folder (the docs check fails on a row for a folder that does not exist).
The usual ones: architecture (how each part works, one topic per file), runbooks (one page per
alert or operation), planning (active projects), research (point-in-time), archive (never loaded
unless asked) and standards (planted fixtures). See the marketplace's docs-layout pattern.

Package and app guides live beside their code (`packages/*/README.md`, `apps/*/README.md`).

## When working on X, read Y

| Task | Read |
|------|------|
| What a domain word means; naming a new type or column | `docs/GLOSSARY.md` |
| Standards: which check enforces what, planted fixtures, adding an arch or lint rule | `docs/standards.yaml` |
| Whether a choice needs a decision record | `docs/decisions/TEMPLATE.md` |

## Ownership

| Code | Doc |
|------|-----|

## External skills we use

| Skill | When |
|-------|------|
| `/flowstate` | Every session: the working style |
| `dev:delete-comments` | Cutting comments, or `comment-budget` failing |

## Registry

| Doc | Status |
|-----|--------|
| `docs/GLOSSARY.md` | current |
| `docs/decisions/TEMPLATE.md` | current |
