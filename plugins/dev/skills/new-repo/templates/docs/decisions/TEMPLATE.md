---
status: current
verified: YYYY-MM-DD
---

# Decision record template

Copy this file to `docs/decisions/NNNN-<slug>.md`, where NNNN is one past the highest number in the
folder, and add its row to the Registry in `docs/MAP.md`. Decisions are append-only: a later change
is an addendum or a new record that supersedes this one, never an edit of what was decided.

## Write one only when all three are true

1. **Hard to reverse.** Changing your mind later costs real work: a migration, a vendor swap, a wire
   break, a rewrite of callers.
2. **Surprising without context.** A reader of the code would ask "why on earth is it done this way?"
   and might "fix" it.
3. **A real trade-off.** There were genuine alternatives and this one was picked for stated reasons.

If any one is missing, skip the record: an easy reversal is just reversed, an obvious choice needs no
defence, and a choice with no alternative has nothing to record. Put a rule in `docs/standards.yaml`
and a how-to in `docs/architecture/` instead.

Good subjects: the architecture's shape, how two domains talk, a technology with lock-in, a boundary
or an explicit no, a deliberate departure from the obvious path, a constraint the code cannot show, a
rejected alternative someone will propose again.

## The record

Only the title, the header lines and the decision are required. A record can be one paragraph; add a
section only when it carries something a reader needs.

```md
---
status: current
verified: YYYY-MM-DD
---

# NNNN — <the decision as a sentence>

- Date: YYYY-MM-DD
- Status: proposed | accepted (who, when) | superseded by NNNN
- Enforced by: <the check ids in docs/standards.yaml, or "nothing yet">

<One to three sentences: the situation, what was decided, and why.>

## Options

<Only when the rejected alternatives are worth remembering: each one and why it lost.>

## Consequences

<Only when a downstream effect is not obvious: what now has to be true, what gets harder.>
```
