# Docs layout: a retrieval contract, not a library

> How a repo's docs are laid out so an agent loads the right ones and no more. Golf's is the
> worked example (`golf/docs/MAP.md`). `dev:new-repo` seeds the skeleton; `standards docs`
> (`@bokendell/standards/docs`) keeps it honest.

## The rules

1. **`docs/MAP.md` is read first.** It says which doc to load for which task. Nothing else is
   loaded unless a row names it.
2. **Docs point at sources of truth; they never copy them.** Routes, error codes, env vars, metric
   names, rule lists, job lists and counts live in code or generated files. A doc links the source.
3. **One topic per file.** Split a doc that covers two tasks; a row in MAP names one file per task.
4. **Records of a moment are exempt from upkeep and from loading.** Decisions, plans, research,
   dated QA runs and the archive are history: read only when a row or the user asks.
5. **The check runs on every living doc**: dead links and paths, `pnpm` scripts that do not exist,
   vendors the repo removed or bans.

## The folders

| Folder | Holds | Load it |
|---|---|---|
| `docs/MAP.md` | The retrieval contract | First, always |
| `docs/GLOSSARY.md` | The domain words and where each lives in code | Before naming anything, or when a term is unclear |
| `docs/architecture/` | How each part works today, one topic per file | When a MAP row names it |
| `docs/decisions/` | Numbered decision records, append-only; `TEMPLATE.md` says when to write one | For "why was X chosen" |
| `docs/standards.yaml` + `docs/standards/fixtures/` | Every enforced rule, its check, its planted violation (see `standards.md`) | When adding or changing a rule |
| `docs/runbooks/` | One page per alert or operation | When an alert or a MAP row points there |
| `docs/planning/` | Active project work, one folder per project | Only the project you are on |
| `docs/research/` | Point-in-time vendor and platform research | Only when a row names it |
| `docs/archive/` | Superseded docs | Never, unless asked |

Package and app guides live beside their code (`packages/*/README.md`, `apps/*/README.md`).

## MAP.md

```md
---
status: current
verified: YYYY-MM-DD
---

# Docs Map

> Retrieval contract. Read this first; load other docs only when a row below says to.

## Folder layout
| Folder | Holds | Load it |

## When working on X, read Y
| Task | Read |
| What a domain word means; naming a new type or column | `docs/GLOSSARY.md` |
| Standards: which check enforces what, adding a rule | `docs/standards.yaml` |

## Ownership
<!-- machine-parsed: backticked glob cell + backticked repo-root-relative doc cell, two cells only -->
| Code | Doc |
| `packages/db/**` | `docs/architecture/db.md` |

## External skills we use
| Skill | When |

## Registry
| Doc | Status |
```

A task row names the task in the words an agent would use ("a status column", "where an API route
goes"), then the one or two files to read.

## GLOSSARY.md

One line per word, bold, then where it lives in code. Value sets are named by their constant, never
copied. An _Avoid_ list names the words the code already uses for something else. Terms the code
uses two ways are listed at the end, recorded until they are renamed.

One glossary per bounded context. A product that is one context (golf) keeps one file; split only
when two parts of the code use the same word for different things on purpose.

## Decisions (ADRs)

Write a record only when all three are true:

1. **Hard to reverse**: changing your mind costs a migration, a vendor swap, a wire break, a rewrite
   of callers.
2. **Surprising without context**: a reader would ask "why on earth?" and might "fix" it.
3. **A real trade-off**: there were genuine alternatives and this one was picked for stated reasons.

Missing one? Skip the record. A rule goes in `standards.yaml`; a how-to goes in `architecture/`.
Records are append-only: a change is an addendum or a new record that supersedes it. Only the title,
the header lines and the decision are required.

## Front matter

Every living doc opens with `status: current | draft | superseded` and `verified: YYYY-MM-DD`. A
doc not verified in a long while is a candidate for the archive, not for an edit nobody checks.
