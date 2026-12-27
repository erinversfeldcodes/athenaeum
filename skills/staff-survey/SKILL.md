---
name: staff-survey
description: A stewardship survey of existing code, not a diff: evidence-based design critique with concrete rewrite sketches, candidates for simplification checked against the repository's goals, and a verdict per test on whether it is a real guarantee. Produces a ledger for a person to approve before any ticket is made. Use when asked how to simplify a subsystem, whether a test suite tests anything, to bring an area up to standard, or before a cleanup or refactor.
---

# staff-survey

[staff-review](../staff-review/SKILL.md) judges a change. This judges what is
already there. It answers four questions with evidence and proposes; it deletes
and edits nothing.

It is run in the [staff engineer](../staff-engineer/SKILL.md)'s seat, whose
tone, values, ladder, evidence standard, registers and rules apply and are not
restated. The conventions in [the skills README](../README.md) apply.

1. **How should this be written instead?** A concrete rewrite sketch for each
   significant finding, not a direction, biased toward less code and toward a
   higher rung of the bug-catching ladder.
2. **What can the system lose?** Simplification and deletion candidates, each
   checked against the repository's goals.
3. **Do the tests guarantee anything?** A verdict per test, backed by a probe.
4. **Is this good to use?** For user-facing scope, judged by using it, not by
   reading the source.

## Input

A scope: a component, a subsystem, one suite, one capability. If none is given,
ask which: a deep survey of one area is worth more than a shallow sweep of the
whole repository. Name the scope's components (`manifest:components.*.paths`).

## Steps

1. **Load the context.** Goals (`manifest:docs.goals`), architecture
   (`manifest:docs.architecture`), decision records (`manifest:docs.decisions`)
   and stories (`manifest:docs.stories`), where declared. Where goals are not
   declared, say so at the top of the ledger: every simplification below is
   then goal-check pending, and none is recommended.

2. **Read the load-bearing code yourself.** Delegating reading to others is
   fine for breadth; the files the scope's behaviour turns on, you read.

3. **Get a behavioural baseline by running it.** Run the scope's tests
   (`manifest:components.*.test`) and, for user-facing scope, the stack
   (`manifest:stack.start`, `manifest:stack.ready`), and use it as the persona
   says. Behaviour claims cite a command and its output.

4. **Probe the tests.** For the tests that carry weight, use
   [mutation-probe](../mutation-probe/SKILL.md). Then give each a verdict:
   - **keep**: a real guarantee;
   - **strengthen**: guards the behaviour but misses cases (name them);
   - **rewrite**: asserts the wrong thing, or only that something happened;
   - **consolidate**: repeats another test's guarantee;
   - **remove**: guards nothing, or only its own mocks.
   A suite mocked so heavily that it only exercises the mocks is a finding of
   its own.

5. **Find simplifications.** For each candidate (a module, an option, a layer,
   a code path), say what it costs to keep, what it would take to lose, and what
   in the goals it serves. If a goal or an upcoming ticket needs it, it stays.

6. **Design it twice.** For the most significant finding, sketch a second,
   different design and say what each costs. The point is to see the trade, not
   to win.

7. **Write the ledger.** One paragraph verdict; what is right and must be
   protected; findings, each in one of the persona's registers with its
   evidence and sketch; simplification candidates
   with their goal check; test verdicts with probe evidence; the design-twice
   sketch; what you did not cover; and a proposed breakdown into tickets.

8. **Stop for approval.** The ledger is a proposal. Only after a person has
   ruled on it, make tickets for what they accepted. If nobody can answer,
   deliver the ledger with the questions and your recommended default for each,
   and make no tickets.

## Rules

- **No production edits, no deletion.** A verdict that something should go
  becomes a ticket, never an edit.
- **Cite the goal for every deletion**, or mark it goal-check pending.
- **Scope honestly.** Say what you did not cover.
