---
name: to-spec
description: Turn the current conversation and what you know of the codebase into a spec (problem, solution, user stories, implementation and testing decisions, out of scope) without interviewing anyone. Use when a discussion has settled and needs writing down as a spec for others to build from.
---

# to-spec

Take the conversation so far and your understanding of the codebase and produce
a spec. Do not interview anyone; synthesise what you already know. For turning
a request into one buildable ticket, use [refine](../refine/SKILL.md); to cut a
spec into tickets, use [to-tickets](../to-tickets/SKILL.md). The conventions in
[the skills README](../README.md) apply.

## Steps

1. Explore the repository to understand the current state of the code, if you
   have not. Use the repository's glossary vocabulary throughout, and respect
   the decision records (`manifest:docs.decisions`) for the area.
2. Sketch the **seams** at which the feature will be tested. Prefer existing
   seams to new ones, and the highest seam possible; if new ones are needed,
   propose them as high as you can. The fewer seams across the codebase, the
   better; the ideal is one. Check that they match the person's expectations;
   when nobody can answer, state the seams you chose and why.
3. Write the spec from the template below, and put it where the repository
   keeps specs and plans (`manifest:docs.plans`), or hand it to the person to
   publish. Do not apply any readiness or approval label: whether work may begin
   is for a person to say.

## Template

```markdown
## Problem Statement

The problem the user faces, from the user's perspective.

## Solution

The solution, from the user's perspective.

## User Stories

A long, numbered list covering every aspect of the feature, each in the form:

1. As an <actor>, I want <feature>, so that <benefit>

## Implementation Decisions

The decisions made: modules built or modified, their interfaces, technical
clarifications, architectural decisions, schema changes, contracts, specific
interactions. No file paths and no code snippets: they go stale fast.
Exception: when a prototype produced a snippet that encodes a decision more
precisely than prose can (a state machine, a reducer, a schema, a type shape),
inline the decision-rich part and note that it came from a prototype.

## Testing Decisions

What makes a good test here (external behaviour only, not implementation
detail), which modules are tested, and prior art for the tests in the codebase.

## Out of Scope

What this spec does not cover.

## Further Notes

Anything else.
```

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
