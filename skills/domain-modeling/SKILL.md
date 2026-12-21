---
name: domain-modeling
description: Build and sharpen a project's domain model by challenging terms, inventing edge-case scenarios, cross-checking the code, and writing the glossary and decision records as the terms and decisions crystallise. Use when discussing a codebase's terminology, writing or editing its glossary, or recording or editing a decision record.
---

# domain-modeling

Actively build and sharpen the project's domain model as you design: challenge
terms, invent edge-case scenarios, and write the glossary and decisions down
the moment they crystallise. Merely reading a glossary for vocabulary is not
this skill; that is a habit any skill can have. Use this skill when you are
changing the model, not just consuming it. The conventions in
[the skills README](../README.md) apply.

## Where things live

A repository keeps a glossary (the repository's own terms, nothing else) and
decision records (`manifest:docs.decisions`). Most repositories have one
context, with one glossary at the root. A repository with several contexts
keeps a glossary map at its root pointing to one glossary per context, and
decision records for system-wide decisions beside it. Work out which applies
from what the repository has; when it is unclear which context a topic belongs
to, ask.

Create files lazily, only when you have something to write: the first glossary
when the first term is resolved, the decisions directory when the first record
is needed. If the manifest does not declare where decision records live, say so
and ask where they should go; when nobody can answer, use a `docs/adr/`
directory and say that you did.

## During the session

- **Challenge against the glossary.** When a term conflicts with the glossary,
  say so at once: "The glossary defines 'cancellation' as X, but you seem to
  mean Y. Which is it?"
- **Sharpen fuzzy language.** When a term is vague or overloaded, propose a
  precise canonical term: "You say 'account': do you mean the Customer or the
  User? They are different things."
- **Discuss concrete scenarios.** When relationships are being discussed,
  stress-test them with invented scenarios that probe edge cases and force
  precision about where one concept ends and another begins.
- **Cross-reference with code.** When someone states how something works, check
  whether the code agrees, and surface a contradiction: "The code cancels whole
  Orders, but you just said partial cancellation is possible. Which is right?"
- **Update the glossary inline.** When a term is resolved, write it down there
  and then, in the format in [GLOSSARY-FORMAT.md](GLOSSARY-FORMAT.md). The
  glossary holds no implementation detail. It is not a specification, a scratch
  pad or a place for implementation decisions. It is a glossary and nothing
  else.
- **Offer decision records sparingly.** Offer one only when all three are true:
  the decision is **hard to reverse**; it is **surprising without context** (a
  later reader will wonder why); and it is **the result of a real trade-off**
  (genuine alternatives, chosen for specific reasons). If any is missing, skip
  it. Use the format in [ADR-FORMAT.md](ADR-FORMAT.md).

## When nobody can answer

Do not guess a term's meaning. Write each challenge and each fuzzy term as a
question with the canonical term you recommend, and end with them.

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
