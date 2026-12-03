# Pointing a repo at flowstate

Flowstate is the method; the repo owns its rules. Keep it that way.

- **AGENTS.md** gets one line near the top: "Work in flowstate mode (`/flowstate`). This file's rules win where they are more specific." Do not copy flowstate's text in.
- **Repo skills** that brief subagents start every brief with the flowstate first line (`Read <flowstate>/worker.md before anything else.`) and then add only what the repo needs: its gate command, its paths, its domain rules. Resolve `<flowstate>` with `ls -d ~/.claude/plugins/cache/*/flowstate/*/skills/flowstate | sort -V | tail -1`.
- **Verification skills** stay in the repo. Flowstate says "run the repo's one gate command"; the repo's skill names it.
- **Cloud routines** put `/flowstate` (or "run in flowstate mode") first in the routine prompt, and install the marketplace plugin in the session setup.
- **Domain rules** (architecture bans, error tables, naming) stay in the repo's `AGENTS.md`, checks and skills. Flowstate never names a repo's domain.
- When flowstate is active, a separate "smallest change" plugin is redundant; disable it to avoid two copies of the same rule in context.
