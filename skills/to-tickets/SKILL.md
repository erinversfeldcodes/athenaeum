---
name: to-tickets
description: Break a plan, a spec or the current conversation into tracer-bullet tickets, vertical slices that are each verifiable alone and each declare the tickets that block them, with wide refactors sequenced as expand then migrate then contract. Use when work is to be split into tickets, or a spec is ready to be cut up.
---

# to-tickets

Break a plan, spec or conversation into a set of **tickets**: tracer-bullet
vertical slices, each declaring the tickets that **block** it. For one ticket
from one request, use [create-ticket](../create-ticket/SKILL.md); to plan a
whole programme of work in waves, use [campaign](../campaign/SKILL.md). The
conventions in [the skills README](../README.md) apply, and the repository's
own ticket template (`manifest:docs.ticket_template`) is the shape of each
ticket.

## Steps

### 1. Gather context

Work from what is in the conversation. If given a reference (a spec path, a
ticket), read its full body and comments.

### 2. Explore the codebase

If you have not, explore it to see the current state. Titles and descriptions
use the repository's glossary vocabulary and respect its decision records
(`manifest:docs.decisions`). Look for prefactoring that makes the change easy:
make the change easy, then make the easy change.

### 3. Draft vertical slices

- Each slice cuts a narrow but complete path through every layer (schema,
  interface, tests): vertical, not a horizontal slice of one layer.
- A completed slice is demonstrable or verifiable on its own.
- Each slice is sized to fit one fresh context window.
- Any prefactoring comes first.

Give each ticket its **blocking edges**: the tickets that must complete before
it can start. A ticket with no blockers can start at once.

**Wide refactors are the exception.** A wide refactor is one mechanical change
(rename a column, retype a shared symbol) whose **blast radius** fans across the
whole codebase, so one edit breaks thousands of call sites at once and no
vertical slice can land green. Do not force it into a tracer bullet; sequence it
as **expand then contract**. First expand: add the new form beside the old so
nothing breaks. Then migrate the call sites in batches sized by blast radius
(per package, per directory), each batch its own ticket blocked by the expand,
keeping checks green from batch to batch because the old form still exists.
Finally contract: delete the old form once no caller remains, in a ticket
blocked by every migrate batch. When even the batches cannot stay green alone,
keep the sequence but let them share an integration branch that all block a
final integrate-and-verify ticket; green is promised only there.

### 4. Present the breakdown

Present a numbered list. For each ticket show the **title**, **blocked by**
(or "none: can start at once") and **what it delivers**, the end-to-end
behaviour it makes work. Ask whether the granularity is right (too coarse, too
fine), whether each ticket depends only on tickets that genuinely gate it, and
whether any should merge or split. Iterate until the person approves. When
nobody can answer, end with the breakdown and these questions, each with your
recommended answer.

### 5. Hand over the approved tickets

Write one ticket per file or issue, in dependency order (blockers first) so
each ticket's blocking edges can name real identifiers. Use the tracker's
native blocking relation where it has one; otherwise state "Blocked by" in the
ticket. Do not close or modify any parent ticket. Do not apply a label that
authorises work to start: that is a person's decision.

Each ticket carries: an optional parent; **what to build** (the end-to-end
behaviour, not a layer-by-layer list); **acceptance criteria** as a checklist of
observable conditions; and **blocked by**. Avoid file paths and code snippets,
which go stale, except a prototype's decision-rich snippet as in
[to-spec](../to-spec/SKILL.md).

The **frontier** is every ticket whose blockers are all done; for a purely
linear chain, work top to bottom.

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
