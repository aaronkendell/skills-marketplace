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
| `docs/architecture/` | How each part works today, one topic per file | When a task row or an ownership row names the file |
| `docs/decisions/` | Numbered decision records, append-only; `TEMPLATE.md` says when to write one | For "why was X chosen"; never edit a past record |
| `docs/runbooks/` | One page per alert or operation | When an alert or a task row points here |
| `docs/planning/` | Active project work, one folder per project | Only the project you are working on |
| `docs/research/` | Vendor and platform research, point in time | Only when a row names it |
| `docs/archive/` | History and superseded docs | Never, unless asked |
| `docs/standards/` | Planted fixtures for `docs/standards.yaml` | When adding or changing a standard |
| `docs/GLOSSARY.md` | The domain words and where each lives in code | Before naming anything in a domain, or when a term is unclear |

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
