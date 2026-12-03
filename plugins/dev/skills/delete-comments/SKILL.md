---
name: delete-comments
description: >
  Purge the comments from one unit of a codebase (a domain, a package, an app area): what to
  delete, the few kinds to keep, how to turn a needed why into one line, and how to prove no code
  changed. Use when asked to clean up, purge or cut comments, when a `comment-budget` guard fails,
  or before a unit's code-quality pass. Comment-only: never touches code. A repo's own
  delete-comments skill names its units, pragmas and commands; load it too when it exists.
---

# Deleting comments

A comment earns its place by saying what the code cannot: a constraint from outside, a decision
with a record, a reason a reader would otherwise undo. Everything else repeats the code, goes
stale, and is read as truth when it is not. The default is delete. When you are not sure a keep
rule applies, delete it.

The `comment-budget` rule (`@bokendell/standards/rules/comment-budget`) holds the line: no file's
counted comment lines grow past its shrink-only baseline, and a file with no entry carries at most
a small allowance (4). A purge drives the baseline down.

## Scope one unit

One unit at a time: a domain with its API folder and client files, or one app area. Tests are in
scope: they carry as much narration as the code. The repo's own skill names its units.

## Delete

- **Narration**: "Load the friends, then map them." The code says it.
- **Restated code**: a doc that repeats the name, `// Verify deleted` above the assertion that
  checks it.
- **Section banners**: `// =====`, `// --- Input schemas ---`. A `describe` names a section; a
  barrel needs none.
- **History**: "was `ConflictError`", "until last month this did nothing", "renamed from", "moved
  from". Git holds history. Keep the rule the incident produced, drop the story.
- **Who said it**: "the owner said", "per review". If it is a decision, it has a record; point at
  the record or state the rule.
- **Design chatter and NOTE/TODO essays**: an open problem is a ticket. A known limit you are
  leaving in place is a `shortcut: <limit>, <ticket>` line.
- **Stale claims**: a comment naming a file, function or layer that no longer exists. Check before
  keeping any path a comment names.
- **Orphans**: a comment with nothing under it, or a doc left above the wrong declaration.
- **Commented-out code**.

## Keep

The budget does not count these, and the purge keeps them:

- **TSDoc on an exported symbol or its members**, when it says something the signature does not (a
  unit, a fail-closed default, who may call it). One that only restates the name is deleted.
- **Decision pointers**: `ADR-0031`, `decision 0030`, `docs/decisions/…`.
- **A vendor or platform constraint with its link**: the behaviour we cannot change and where it is
  documented.
- `@generated` and licence headers.
- **Directives**: `oxlint-disable…`, `@ts-…`, `arch-allow <rule>: <why>`,
  `test-integrity-waiver(<rule>): <why>`, `@vitest-environment`. Check a lint suppression still
  needs to exist; if the rule protects correctness, the suppression is a bug, not a comment to keep.
- **The repo's pragmas**: `shortcut: <limit>, <ticket>` everywhere, plus whatever the repo's budget
  config lists (golf: `contract:`, `notification-no-link:`, pre-launch assumptions).
- **A one-line why** the code cannot show (counted, but welcome within the budget): "Tiebreak by
  id: rows often share `createdAt`", "A security filter must not page."

## Shrink a needed why to one line

Most long comments hold one sentence worth keeping inside a paragraph of context. Find it, then:

- **Say the rule, not the story.** Nine lines on a ticket become "`status` goes in `filters`: a
  top-level `status` is dropped by the schema and the query returns every row (TICKET-595)."
- **Name the constraint, cut the reasoning chain.** A paragraph restating what a seam already
  guarantees is deleted.
- **One clause per fact.** If it needs three facts, it is a short TSDoc on the export, not a block
  above a statement.
- **No hedges or emphasis**: no IMPORTANT, NOTE, "deliberately", "simply", capitals for stress.
- **A surprise in our own code** is a reason to rename, type or restructure it, not a reason to keep
  the essay. Do not do that refactor in the purge: delete the comment and list the symbol under
  "Refactor candidates" in your report.

## Run the purge

1. List the unit's files and every comment in them with its line (a `ts.getLeadingCommentRanges` /
   `getTrailingCommentRanges` walk, or read the files).
2. Decide each comment against the lists above. Read the code around anything you cannot judge from
   the text.
3. Edit comments only. Replace a block with its one line, delete the rest; leave no double blank
   lines (the formatter cleans them).
4. **Prove no code changed.** For every touched file, print the `HEAD` version and the new one with
   `ts.createPrinter({ removeComments: true })` and compare; any difference is a mistake to revert.
   Reviewing the diff by eye is the fallback for a handful of files only.
5. Run the repo's format, lint, type-check and the unit's tests.
6. **Regenerate the baseline downward** (the repo's baseline command, or the guard's file snapshot).
   The baseline diff must show only lower numbers and removed entries. A raised number means a file
   grew: fix the file, never commit the raise.

## Report

Lines removed (all comments and counted, before and after), files touched, the baseline's new
total, refactor candidates (symbols whose comment explained a surprise), and anything skipped.
