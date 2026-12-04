---
name: test-audit
description: Audit a ticket's test coverage cell by cell, each behaviour at each layer it crosses, and verify every cell against the real test suites, producing a numbered punch list of gaps. Run as a baseline before implementation, where it is the work queue, and again after, where it is the exit criterion. Use when asked to audit test coverage, map what is tested, set a coverage baseline for a ticket, or re-baseline after the work.
---

# test-audit

A baseline audit, written before the work, is the queue of tests still to
write. The same audit re-run after the work is the exit criterion: the ticket
is done when it is green. It answers whether each behaviour is **tested**.
Whether it is **built** is [feature-completeness](../feature-completeness/SKILL.md),
and that must have passed first for any named story.

The conventions in [the skills README](../README.md) apply.

## Build the grid

1. **List what to cover.** The ticket's user stories (`manifest:docs.stories`)
   and its per-layer requirements.
2. **Choose the layers.** A layer is a place a behaviour can break, and which
   there are depends on the repository: entry points and their guards, storage,
   events and lifecycle, background work, calls to outside services, caching,
   the user interface's states, operations (metrics, logs), performance, cost.
   Take them from the components the ticket touches
   (`manifest:components.*.paths`) and from the repository's testing standard
   if it has one. A layer the repository does not have is not in the grid.
3. **One row per story, one pair of columns per layer:** the happy path and
   the sad path. Abuse and failure live in the sad column.

## Classify every cell

- **covered**: real coverage;
- **shallow**: a test exists and would survive the behaviour breaking;
- **missing**: nothing;
- **not applicable**, with a one-line reason each time: covered at a higher
  level (and which), genuinely not applicable, or a deliberate design decision.

Every applicable cell also names its **validation path**: how the behaviour is,
or will be, proven, at the right layer per
[write-validation-test](../write-validation-test/SKILL.md). "Hard to test in a
browser" is not a reason for not applicable: it sends the cell to a test that
reaches the state the way a person would. A behaviour with no validation path
is a missing cell.

## Rules

1. **Never invent a test.** Every covered cell cites a test file and its
   description, verified by finding it in the suites
   (`manifest:components.*.test` runs them; find the files by
   `manifest:components.*.paths`).
2. **A missing test is not a missing feature.** Check the code before deciding.
   If the feature is not built, that is a feature gap, not a test gap, and it
   is [feature-completeness](../feature-completeness/SKILL.md)'s to report.
3. **Never reach green by reclassifying a named story's core behaviour as not
   applicable**, or as "see another ticket". Not applicable is only ever for a
   layer that genuinely does not apply to a *built* story.
4. **Shallow is judged, not guessed.** For the cells that matter, probe
   ([mutation-probe](../mutation-probe/SKILL.md)); a covered cell the probe
   survives is shallow.
5. **Write as you verify.** Keep the audit in a file or section and add to it
   cell by cell, so an interrupted run loses little.

## Output

- A summary of the layers, a coverage tally, the full grid, and a **numbered
  punch list**: for every missing or shallow cell, an id, the cell, the test
  needed, and where it goes.
- Embed it in the ticket under its own heading, with a definition-of-done item:
  the audit is green, every cell covered or not applicable with a reason, none
  missing or shallow, and regenerated as the final step.
- Return a short summary: counts, the size of the punch list, two or three key
  gaps. Not the audit itself.

## Baseline and re-baseline

- A **baseline** is made before the work, and most cells will be missing: that
  is the queue. Mark it a baseline.
- A **re-baseline** is made after, and is discovery, not a rubber stamp:
  re-verify every cell against the suites as shipped. It is green only when
  every cell is covered or not applicable. Force nothing. Fold in what the work
  taught: bugs found, requirements that changed.
- Residual missing or shallow cells that exceed the ticket's scope become
  tickets through [verify-and-followup](../verify-and-followup/SKILL.md).

## Scale

For many tickets, one audit each, in parallel: they are independent. Then
spot-check a sample of cited tests in each to confirm they exist.
