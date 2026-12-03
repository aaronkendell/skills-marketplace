# Quality skills flowstate adopts by reference

Flowstate does not copy these. Load the leaf skill in full when its trigger fires, follow it, and name it in your reply.

## How to load them

- **mattpocock-skills** are invocable: use the Skill tool with `mattpocock-skills:<name>`.
- **pstack** skills refuse the Skill tool. Read the file instead: `ls -d ~/.claude/plugins/cache/*/pstack/*/skills/<name>/SKILL.md | sort -V | tail -1`. pstack skills use another editor's tool and model names; map them to the session's own tools, and never pass a model name the Agent tool does not list.
- If a plugin is not installed (some cloud sessions), apply the one-line gist below and say the leaf was unavailable.

## When to reach for each

| Trigger | Skill | Gist |
| --- | --- | --- |
| A bug whose cause you do not know yet | `mattpocock-skills:diagnosing-bugs` | Reproduce first, form hypotheses, test them one at a time, fix the root. |
| A plan or design the user wants stress-tested, or one you are unsure of | `mattpocock-skills:grilling` | Ask one hard question at a time until the plan has no open branch. |
| An unfamiliar library, API or prior art | `mattpocock-skills:research` | Read primary sources, cite them, separate fact from inference. |
| Naming the domain, or logic that branches on concepts nobody has named | `mattpocock-skills:domain-modeling` (ideas) | Agree the nouns and their states before the code. |
| New behaviour with a clear contract | `mattpocock-skills:tdd` (ideas) | One failing test, the least code to pass, refactor, repeat. Behaviour, not internals. |
| A module that might be a pass-through | `mattpocock-skills:codebase-design`, the deletion test | Imagine deleting it: if complexity vanishes, delete it. |
| A change you do not fully trust, or one that touches shared code | pstack `blast-radius` | Find what breaks beyond the diff; prove the safety fact by running code. |
| A contested design or a change worth breaking on purpose | pstack `interrogate` | Adversaries try to break it; only findings proven by a run survive. |
| Reporting or acting on a number you measured | pstack `benchmark-checklist` | Check the limiter, repeatability, relevance, and that the work happened. |
| Any prose: replies, PR bodies, docs | pstack `unslop` | Cut AI tells. |
| Docs, READMEs, PR descriptions, commit messages | pstack `technical-writing` | Structure by reader need, plain sentences, one instruction per step. |
| Cutting comments, or a `comment-budget` guard failing | `dev:delete-comments` | Default delete; keep only what the code cannot say; prove no code changed. |
| Uncertain UI or a design fork | `mattpocock-skills:prototype` | Throwaway variants in a scratch dir, compared on the real surface. |

"(ideas)" means take the method, not the whole ceremony: flowstate's smallest-change rule still sizes the work.
