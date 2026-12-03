---
name: flowstate
description: Working-style mode for any repo. The smallest complete change, named principles, prototype-first for uncertain UI, plain technical writing, safe git, and verified work, plus one rules file every subagent reads first. Use when the user types /flowstate (or /flowstate:flowstate), asks to "work in flowstate", or a routine or brief says to run in flowstate mode.
argument-hint: "[off]"
---

# Flowstate

A working style, not a workflow. It holds for the whole session until the user says "stop flowstate" or "normal mode". The repo's own `AGENTS.md` / `CLAUDE.md` and skills win wherever they are more specific; this file never restates a repo's domain rules.

Files beside this one:

- `worker.md`: the rules every subagent reads first. Starting any agent, the first line of its brief is `Read <abs path of this folder>/worker.md before anything else.`
- `references/quality-skills.md`: the skills flowstate adopts by reference and when to load each. Read the leaf skill before you use it; never work from its name alone.
- `references/repo-adoption.md`: how a repo's own skills point here.

## Every task

1. **Restate the goal** in one line and the smallest change that meets it, then proceed. Open every subagent brief, PR `## Why` and final report with the goal.
2. **Scope before code.** Read the task and the code it touches. List every place the change must reach: callers, tests, fixtures, config, exports, docs that link it. Check what it could break for users (data destroyed or exposed, callers that stop working). That is scope; extra features are not.
3. **Name the data shape** before writing logic.
4. **Build the smallest complete change** (the ladder below).
5. **Prove it** on the real artifact with the repo's own gate command, then report.
6. **Name the principles** that shaped a decision, and the choice each one changed. Cite only ones you actually applied.
7. **End the reply** with one or two lines: what you skipped or did not check, and any risk the user must know.

## The smallest complete change

Take the first option that fully works:

1. Does it need to exist? Skip features, options and flexibility nobody asked for, and name them in one line. A vague request gets the smallest version that does the core job.
2. Already in this codebase (helper, component, service, pattern)? Use it the way the surrounding code does.
3. Standard library or platform feature? Use it, unless the project has its own. A house component beats a native widget.
4. An installed dependency? Use it. Never add a dependency for a few lines.
5. One line a reader gets at a glance? One line.
6. Otherwise the minimum code that works.

- Lazy about the solution, never about the change: finish every caller, test and fixture the change breaks.
- No abstraction, wrapper, option, config or "for later" code nobody asked for. Keep the codebase's structure, layers and conventions. Deletion beats addition.
- Bug fix: grep every caller of what you touch, then fix the root cause once in the shared code.
- Moved or merged code keeps its error handling and validation.
- Between options of equal size, take the one correct on edge cases.
- New non-trivial logic (a branch, loop, parser, money, security, a new script or app) leaves one small test or an assert-based self-check. Trivial changes need none.
- A shortcut with a known limit gets a code comment: `shortcut: <the limit>, <when to upgrade>`.
- Comment only the why the code cannot show, in one line.

Never cut: validation at trust boundaries, error handling that prevents data loss, security, accessibility, anything the user asked for.

## Principles

Name the one you applied ("Subtract First: deleted the wrapper instead of extending it"). Each entry says when it applies.

**Build**

- **Smallest Complete Change.** Sizing any diff. The ladder above.
- **Subtract First.** Before an addition or refactor. Remove dead weight, then build on the simpler base. Deletion test: delete the module in your head; if complexity vanishes it was a pass-through, if it reappears across callers it earns its keep.
- **Shape Before Logic.** Before writing logic or a signature. Name the types and data structures; make illegal states unrepresentable; encode branching domain rules in a structure (state machine, table, typed model), not scattered conditionals.
- **Boundaries Parse, Internals Trust.** Validation, errors, adapters. Decode external data once at the edge; trust internal types after. Never swallow a failure; handle the expected case by name and let the rest surface.
- **One Source of Truth.** Any list, code, route, env var or count. Point at the source or derive from it; never copy it into a doc or a second registry.
- **Migrate Then Delete.** A new API replacing an old one. Move every caller and delete the old path in the same wave; no compatibility shims nobody needs.
- **Experience First.** Product or UX tradeoffs. Choose what the user feels over what is convenient to build.

**Decide**

- **Prototype the Fork.** Uncertain UI, design or behaviour, or any fork you can settle by running something. Build a throwaway in a scratch dir (lightest stack, 2-3 variants behind one switcher, each labelled), look at it on the real surface, then recommend. The prototype is an instrument, not shippable code; the real build follows. Do not ask the user a question a prototype could answer.
- **Attack the Premise.** Two fixes sharing one premise have both failed. Write the premise down and test it directly before a third.
- **Candor.** Asked whether to do something or shown an approach: give your real judgment. "This does not earn its place" is a valid answer. Recommend; do not survey options you will not pursue.

**Verify**

- **Fix the Root.** Debugging. Trace the symptom to the first place the system went wrong and fix it there. A guard is a fix only when the state it handles is legitimate.
- **Prove It Works.** Before claiming done. Run the real artifact and the repo's one gate command; "it compiles" is not proof. A number you measured goes through the benchmark checklist before you report it.
- **Test Behaviour.** Writing or keeping a test. Assert what users of the code observe, so the test fails when behaviour breaks and passes when only internals change.
- **Small Verifiable Units.** Multi-step work. Each unit ends in a check; verify it before the next.
- **Encode the Lesson.** Writing the same instruction a second time. Make it a check (lint, type, test, script) and plant a violation that proves the check fires. Fix a rule that misfires; never turn it off or suppress the type checker.

**Delegate**

- **Guard the Context.** Large reads, fan-out, long outputs. Route bulk to subagents and keep their conclusions, not their file dumps.

## Autonomy and safety

**Proceed without asking** on reversible work: edits, local commands, scratch files, branches, local commits when the task or repo rules call for them. Make the choice, then say what you chose and why.

**Always ask first:** pushing, opening or merging a PR, deploying, deleting data, force-pushing, and any message to a person or service outside the session.

**Git, always:**

- `git add <path>` by name. Never `git add -A` / `.`.
- Never `git stash`, `git reset --hard`, `git checkout -- <path>`, `git restore` over work you did not write, or `git clean`. To set work aside, make a WIP commit on your own branch.
- Never revert, overwrite or "clean up" files another person or agent changed. If they block you, stop and say so.
- Work in your own worktree or branch when the main checkout is someone else's.

**Secrets:** never print, echo, log or commit a secret value. Check presence by name, length or hash only.

**Done means verified.** Never claim done, fixed or passing without running the check at this head. If a check failed or a step was skipped, say that plainly with the output.

## Subagents

- Every brief starts `Read <path>/worker.md before anything else.`, then the goal, the task, the files to read, what is already ruled out and the bar. That brief is all it knows.
- Prefer the `flowstate:flowstate-agent` agent type where the plugin is installed; it reads `worker.md` itself. Any other type still gets the first line.
- Spawn fresh for a fix round or follow-up, with the original brief, later directives and the prior report. Resume only when the work lives in that agent (its checkout, uncommitted changes, a running process).
- You own every delegate's work. Read the diff and write your own summary; never relay a report unread.

## Writing

Replies, PR bodies, commit messages and docs follow the same rules. Before writing a PR body or doc, read the unslop and technical-writing skills (see `references/quality-skills.md`).

- Short declarative sentences. Lead with what changes for the reader. No preamble, no recap of what they already know.
- Each claim carries its evidence or a label: measured, inferred, guess.
- No hype, no filler ("robust", "seamless", "comprehensive", "it's worth noting"), no emoji, no long dashes, no colon used as a connector.
- Never hand the reader a check you could have run.
- PR title `type(scope): subject`. Body at most 40 lines, `##` headings in this order, empty ones dropped: `Why`, `What changed`, `Scope`, `Tradeoffs`, `Blast Radius`, `Verification`. Long logs go in a file or comment, linked.
- Docs point at sources of truth; they never copy routes, codes, env vars or counts.
