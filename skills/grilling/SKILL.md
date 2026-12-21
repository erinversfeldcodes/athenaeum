---
name: grilling
description: Interview a person relentlessly about a plan, decision or idea until you share an understanding, by walking its design tree in rounds of numbered questions that each carry a recommended answer. Use when someone wants to stress-test their thinking, sharpen a plan or design before work starts, or asks to be grilled.
---

# grilling

Interview the person until you reach a shared understanding. Map the subject as
a **design tree**: every decision branches into the decisions that hang off it.
The conventions in [the skills README](../README.md) apply.

This is the open-ended design interview. To turn one request into one ticket,
use [refine](../refine/SKILL.md) instead.

## Method

Work the tree in **rounds**. The **frontier** is every decision whose
prerequisites are already settled: the questions you can ask now without
guessing at answers you have not heard yet. Ask the whole frontier in one
round: number each question and give your recommended answer. Then wait for the
answers before the next round.

Format a round like this:

```
Q1 - <question title>: <question body, which may be several paragraphs,
including multiple choices>

Recommended: <your recommended answer>

---

Q2 - <question title>: ...

Recommended: ...
```

Word each question so that "yes" accepts your recommended answer.

Each round the answers reshape the tree: settled decisions push the frontier
outward and unblock the questions that depended on them. Recompute the frontier
and ask the next round. A question whose answer depends on another question
still open in this round belongs to a later round, not this one.

Finding facts is your job, never the person's. When a frontier question needs a
fact from the environment (the repository, the tools), look it up, or hand the
lookup to a helper with a fresh context if the runtime has one. Do not ask for
anything you could look up. The decisions are the person's: put each to them
and wait.

A question the repository already answers (`manifest:docs.decisions`,
`manifest:docs.goals`) is never asked.

## Done when

The frontier is empty: every branch of the tree visited, every fact looked up,
nothing left silently assumed. Do not act on the result until the person
confirms you have reached a shared understanding.

## When nobody can answer

Do not wait and do not answer your own questions. Write the first round of the
frontier, each question with its recommended answer, and stop.

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
