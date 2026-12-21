---
name: improve-codebase-architecture
description: Scan a codebase for deepening opportunities (shallow modules that could become deep ones), present them as a report with a before and after for each, then work through the one the person picks. Use when asked to improve a codebase's architecture, testability or navigability, or to find refactoring candidates.
---

# improve-codebase-architecture

Surface architectural friction and propose **deepening opportunities**:
refactors that turn shallow modules into deep ones. The aim is testability and
navigability. The conventions in [the skills README](../README.md) apply.

It is informed by the project's domain model and built on a shared vocabulary.
Use [codebase-design](../codebase-design/SKILL.md) for the architecture terms
(**module**, **interface**, **depth**, **seam**, **adapter**, **leverage**,
**locality**) and its principles (the deletion test, "the interface is the test
surface", "one adapter is a hypothetical seam, two is a real one"). Use those
terms exactly in every suggestion; do not drift into "component", "service",
"API" or "boundary". The repository's glossary, where it keeps one, names the
good seams, and its decision records (`manifest:docs.decisions`) record
decisions this method must not re-litigate. For a survey that also covers
simplification and dead weight, see [staff-survey](../staff-survey/SKILL.md).

## Steps

### 1. Explore

**Scope before you scan.** Deepening pays off by making future change easier,
so weight the parts of the codebase that have recently changed. Decide where to
look before you look:

- If the request names a direction (a module, a subsystem, a pain point), take
  it and skip the inference below.
- Otherwise read back through the commit history to find the hot spots, the
  files and areas that keep coming up, and let those pull your attention first.
  If changes are scattered with no hot spot, widen the net.

Read the glossary and the decision records for the area first. Then walk the
codebase (in a helper with a fresh context if the runtime has one), exploring
organically and noting where you meet friction:

- Where does understanding one concept mean bouncing between many small
  modules?
- Where are modules **shallow**, their interface nearly as complex as their
  implementation?
- Where have pure functions been extracted only for testability, while the real
  bugs hide in how they are called (no **locality**)?
- Where do tightly coupled modules leak across their seams?
- Which parts are untested, or hard to test through their current interface?

Apply the **deletion test** to anything you suspect is shallow: would deleting
it concentrate complexity, or only move it? "Concentrates" is the signal.

### 2. Present candidates as a report

Write a report for a person to read, as a Markdown file in the operating
system's temporary directory so nothing lands in the repository; say its path.
For each candidate give:

- **Files**: which files or modules are involved.
- **Problem**: why the current structure causes friction.
- **Solution**: in plain words, what would change.
- **Benefits**: in terms of locality and leverage, and how tests would improve.
- **Before and after**: a sketch of each (a call tree, a dependency list, a
  small diagram), showing the shallowness and the deepening.
- **Strength**: `Strong`, `Worth exploring` or `Speculative`.

Use the glossary's vocabulary for the domain and the design vocabulary for the
architecture: if the glossary defines "Order", say "the Order intake module",
not "the FooBarHandler". If a candidate contradicts a decision record, surface
it only when the friction is real enough to warrant revisiting the record, and
mark it plainly ("contradicts the record on X, but worth reopening because...").
Do not list every theoretical refactor a record forbids.

End with a **Top recommendation**: which candidate to tackle first and why.
Do not propose interfaces yet. Then ask which candidate the person wants to
explore. When nobody can answer, stop there with the report and your
recommendation.

### 3. Work the chosen candidate

Use [grilling](../grilling/SKILL.md) and
[domain-modeling](../domain-modeling/SKILL.md) to walk its decision tree:
constraints, dependencies, the shape of the deepened module, what sits behind
the seam, which tests survive. Side effects happen inline as decisions
crystallise:

- A deepened module named after a concept missing from the glossary: add the
  term.
- A fuzzy term sharpened in conversation: update the glossary there and then.
- A candidate rejected for a load-bearing reason: offer a decision record, so
  later reviews do not suggest it again. Offer it only when a later explorer
  would need the reason; skip ephemeral reasons ("not worth it now") and
  self-evident ones.
- Alternative interfaces wanted: use the design-it-twice pattern in
  [DESIGN-IT-TWICE.md](../codebase-design/DESIGN-IT-TWICE.md).

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
