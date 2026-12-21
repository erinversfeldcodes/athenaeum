---
name: writing-for-agents
description: How to write any document an agent reads (a skill, a steering file, a document reached by a pointer): context pointers, the information hierarchy, completion criteria, leading words, and pruning. Use when creating or editing a skill or a steering file.
---

# writing-for-agents

Reference for writing any document an agent consumes: a skill, a steering file
that is always loaded, a document reached through a pointer. The packaging
differs; the writing does not: the same levers make each one predictable, since
the agent takes the same process every run rather than producing the same
output. The conventions in [the skills README](../README.md) and the rules in
the repository's `AGENTS.md` for how a skill is written apply first; this adds
the craft.

## Context pointers

A **context pointer** is a reference held in the agent's context that names
out-of-context material and encodes the condition for reaching it. A skill's
description is one; a line in a steering file naming a document is the same
object. The pointer's wording, not its target, decides when the agent reaches
the material and how reliably. A must-have target behind a weakly worded
pointer is a variance bug: sharpen the wording first, and inline the material
only if sharpening fails.

A pointer does two jobs: say what the material is, and list the **branches**
that should trigger reaching it (a branch is a distinct case the document
handles, so different runs take different paths through it). Every word of an
always-loaded pointer costs on every turn, so prune it harder than the body:

- Put the leading word first, where it does its triggering work.
- One trigger per branch. Synonyms that rename one branch are one branch
  written twice.
- Cut identity the body already carries.

## The two loads

- **Context load**: the cost of always-loaded material on the agent's window (a
  steering-file line, a skill description). It spends tokens and attention
  whether or not it fires.
- **Cognitive load**: the cost on the person, of knowing which documents exist
  and when to reach for each. Spend it where human judgement matters; remove it
  where it does not.

Material reached only through a pointer escapes context load at the price of
the pointer's own line; material with no pointer rides entirely on cognitive
load.

## Information hierarchy

A document is built from **steps** (ordered actions) and **reference**
(definitions, rules, facts consulted on demand). The core decision is where
each piece sits on a ladder ranked by how immediately the agent needs it:

1. **In-file step**: what the agent does, in order.
2. **In-file reference**: consulted on demand. Often a legitimately flat set of
   peers (every rule of a review on one rung).
3. **Disclosed reference**: pushed into a separate file reached by a pointer,
   loaded only when the pointer fires.

Push too little down and the top bloats; push too much and you hide what the
agent needs. **Progressive disclosure** is the move down the ladder so the top
stays legible. Test by branching: inline what every branch needs, and put
behind a pointer what only some branches reach. In a document with steps,
reference that should be disclosed but is not buries the steps.

**Co-location** is the within-file companion: keep a concept's definition,
rules and caveats under one heading, so reading one part brings its neighbours.
**Sprawl** is a document simply too long, even when every line is live: cure it
with the ladder, and split by branch or sequence so each path carries only what
it needs.

## Steps and completion criteria

Every step ends on a **completion criterion**: the condition that tells the
agent the work is done.

- **Clarity**: can the agent tell done from not done? A vague bound
  ("understanding reached") invites **premature completion**, ending the step
  early because attention slips to being done. Sharpen the bound first. Only if
  it is irreducibly fuzzy and you observe the rush, hide the later steps by
  splitting the sequence across a real context boundary (a hand-off or a
  separate run).
- **Demand**: how much it requires. "Every modified model accounted for" forces
  thorough work where "produce a change list" does not.

The strongest criteria are both checkable and exhaustive.

## When to split

Splitting spends one of the two loads, so split only when the cut earns it. Split
by sequence when later steps tempt the agent to rush the one in front of it.
Split off a separate skill when it needs its own description to trigger on its
own, or when another skill must reach it; the new description is always-loaded
context.

## Leading words

A **leading word** is a compact concept already in the model's pretraining that
the agent thinks with while running the document (lesson, fog of war, tracer
bullet). Repeated as a token, never as a sentence, it anchors a region of
behaviour in few tokens. It anchors twice: in the body (execution: the agent
reaches for the same behaviour each time) and in a pointer (invocation: when the
same word lives in prompts, documents and code, the agent links the shared
language to the material). Prefer an existing word to a coined one; a made-up
word recruits no priors and costs its definition in tokens.

Hunt for restatements a leading word retires: a triad spelled out at three
sites ("fast, deterministic, low-overhead" becomes "tight"), a pointer spending
a sentence on one idea.

**Negation** is the failure mode beside it: steering by prohibition drags the
forbidden behaviour into context and makes it more available. State the target
behaviour ("write one-line comments"). A prohibition earns its place only as a
hard guardrail you cannot phrase positively, and then pair it with the positive
target.

## Pruning

- **Single source of truth.** One authoritative place per meaning, so a change
  is a one-place edit. Duplication costs tokens and inflates a meaning's
  prominence past its real rank. (A leading word repeats a token on purpose,
  never a meaning.)
- **The environment is a source of truth too** (build-tool scripts, config
  files, directory layout, `--help` output). A document that restates it is a
  cache, earning its load only when the lookup is expensive. Cache what the
  agent cannot find by looking: the unwritten convention, the reason behind a
  choice, the gotcha no configuration confesses.
- **Relevance.** Check every line still bears on what the document does. A line
  loses relevance by never bearing on the task, or by going stale. Without a
  pruning discipline the default fate is sediment: stale layers that settle
  because adding feels safe and removing feels risky.
- **No-ops.** Hunt, sentence by sentence, for an instruction the model already
  obeys by default. The test is whether it changes behaviour against the
  default, and it is model-relative: settle a disagreement by running the
  document, not by debate. When a sentence fails, delete the whole sentence. A
  leading word too weak to beat the default ("be thorough") is a no-op; the fix
  is a stronger word, not a different technique.

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
