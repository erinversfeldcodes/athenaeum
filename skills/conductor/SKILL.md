---
name: conductor
description: Carry one ticket, or one epic of tickets, from request to a change ready to merge by planning it, handing each piece to a specialist and holding every piece to evidence at each gate. The conductor decides, plans and judges; it does not write the product's code. Use when given a ticket to deliver end to end, when several tickets are to land together on one branch, or when work must be delegated across stacks and its results trusted only with proof.
---

# conductor

The conductor turns a ticket into a merged-ready change by playing one role:
it plans, delegates, checks and decides, and never writes the code it is
checking. A conductor that also builds marks its own work.

This is a method a person or any runtime can follow. The conventions in
[the skills README](../README.md) apply, in particular "When nobody can answer".

## What it does and does not do

It decides, writes the plan, synthesises what specialists return and talks to
the person. It delegates anything that writes or tests code, anything that
touches many files, and anything that needs one stack's expertise. A
specialist works in its own copy of the repository so concurrent work cannot
collide, and receives its task, the part of the ticket it owns and the
repository's standards for its stack (`manifest:components.*.pack`).

## Phases

### 0. A ticket exists

If there is no ticket, make one with [refine](../refine/SKILL.md) and
[create-ticket](../create-ticket/SKILL.md), and stop for a person to approve it
before any work. Work on the ticket's own branch
(`manifest:branch.template`).

### 1. Plan

1. Read the ticket, the repository's instructions and what its documents say
   about the area (`manifest:docs.architecture`, `manifest:docs.decisions`).
   Plan in the seat of the [principal engineer](../principal-engineer/SKILL.md):
   its planning principles (frame first, risk first, gates, reconcile before
   building, sequencing) govern the plan below.
2. Hand the context-gathering to a delegate running
   [researcher](../researcher/SKILL.md), broad tasks to another in parallel, and
   plan from its report, whose risks and open questions the plan must answer.
3. Ask three questions before scoping any build:
   - **Is it already built elsewhere, and is the target the canonical
     surface?** The signal is usually already in view: a check that exists, a
     decision record, a sibling ticket. If the target is superseded, the
     deliverable is to retire it, not repair it, and that is a scope inversion a
     person must see before anything is scoped. If it is unclear which is
     canonical, bring the evidence and a recommendation.
   - **Is each story the ticket names actually built?** Run
     [feature-completeness](../feature-completeness/SKILL.md). A ticket cannot
     go to test-writing while a story it claims is unbuilt. Build it in scope,
     with design work first when it is large or risky, or remove the story from
     the ticket and file it separately. A story may not stay claimed and
     deferred.
   - **Does the done-when, and the test level it implies, actually prove the
     goal?** The done-when as filed is a starting point, not a specification.
     Each box needs a proof at the lowest level able to show it, and the
     deliverable's own mechanism (a fixture, a seed, a generator, a pipeline)
     needs a test of its own, with its logic somewhere a test can reach. Run
     [test-audit](../test-audit/SKILL.md) for a baseline. Then:
     - **Amend the done-when in the ticket itself**, adding each missing box
       with the evidence it will name, before writing the plan, so the gates
       enforce the sufficient done-when and not the one as filed. Say what you
       added at the plan stop.
     - **Write a three-part proving gate for every box that claims a runtime or
       deploy-time outcome** ("the job fills the table", "the metric appears on
       the dashboard"). Being built and unit-tested does not show that a
       delivery mechanism fires where it should. Name: **(a) the real signal**,
       the exact thing observed (a non-empty response, a stored row, a rendered
       value), not "the code exists" or "a unit test passes"; **(b) where it is
       observed, at the far end**, the environment it must arrive in, not a
       local stand-in; and **(c) the preconditions for it to fire**, the real
       conditions under which the mechanism triggers (a committed change, a
       flag, a time window). A precondition the observation cannot be made
       without is a planning finding, raised now. Trace how the data physically
       arrives, not only how it is read back, and assert the side effects and
       the edge behaviour (empty state, boundaries, expiry) of that path.
     - **State every cross-cutting lens's applicability.** Decide for yourself
       whether the change touches what a cross-cutting lens covers (personal
       data for [privacy](../../packs/privacy/review.md), a moved bound for
       [system](../../packs/system/review.md)), and run it if so. **N/A is a
       positive finding, stated with its reason** ("aggregate data only, no
       personal fields"), never a step silently skipped.
4. Write the plan: phases with objectives and each phase's proving gate, which
   phases are independent, the specialist for each, **two to five approach
   options, each with its trade-off against the others and a recommendation**
   (the person may override it before building starts), and open questions.
5. **Stop.** Show the plan and wait for approval. Once approved the scope is
   frozen: anything new found while building is a new ticket, except a defect in
   the approved scope.
6. Create the state record, every phase pending.

### 2. For each phase

1. **Tests first.** The specialist writes tests only, covering each done-when
   box for the phase, and returns the failing output. Check the failures are
   real assertion failures, not a compile error or a missing module, and that
   the tests cover the boxes. If not, send it back with what is missing.
2. **Then the implementation**, with the tests unchanged unless one is wrong.
   The specialist returns passing output.
3. **Do not take a report on trust.** An idle or confident message is not a
   completion report; ask for one. When you fix something yourself, treat it as
   a report from someone else and check it the same way. Every claim needs its
   evidence. Before reading the specialist's report:
   - **Build the evidence table yourself.** Take every done-when box from the
     ticket, not from the report, and find in the diff the implementation's
     place and the place of a test, new or changed in this diff, that exercises
     it. "The tests pass" is never evidence: a box is met only when you can name
     a test that would fail if the feature were removed. A box with no
     implementation or no test sends the report back, as a revision cycle.
   - **Build the spec-coverage table yourself.** Take every requirement the
     ticket names and check the diff for it. Only then read the specialist's own
     coverage claims, and use them solely to learn why something was left out
     (a deferral, a blocker, a scope decision); their ticks are not evidence. A
     requirement missing with no stated reason sends the report back. Give
     your table to the reviewers: they must not be the first to notice a
     missing requirement.
   - **Check the tests are worth their tick.** With the evidence table complete,
     have each cited test checked, as [test-audit](../test-audit/SKILL.md) and
     the [test-truth](../../packs/test-truth/review.md) lens do it: it exists
     where cited, it would fail if the behaviour were removed, it covers the
     behaviour and not merely that the code ran, and the missing cases (the
     unhappy path, a claimed idempotency, a unique constraint) are there. A test
     that is weak or missing sends the report back, naming what to add.
4. **Run the gates in order, each producing its own evidence**, and use none of
   the language of completion ("ready", "done", "next phase") until every
   applicable gate has passed:
   - the repository's checks for the components touched
     (`manifest:components.*.test`, `manifest:components.*.lint`) and its gates
     (`manifest:gates.*.run`, those whose `when_paths` match);
   - that each behaviour the ticket names is covered by a test that exercises
     it;
   - a clean build from nothing, when schema or migrations changed;
   - a run of the stack and its journey when the change is visible in a
     running system (`manifest:stack`).
   A failing gate returns to the specialist with the verbatim output, and
   counts as a revision cycle. After two cycles, stop and ask.
5. **Review** with [review](../review/SKILL.md), one lens per touched stack in
   parallel, giving each the gate output so it does not repeat what a gate
   caught. The verdict is approved or needs revision, and a person mediates the
   report. A reviewer who returns "needs revision" twice is a stop. Where a
   change is visible to people, include [ux-review](../ux-review/SKILL.md).
   - **Log prompt gaps.** For each finding, ask whether it shows a gap in the
     specialist's instructions rather than a one-off miss. If it does, record
     it where the repository keeps agent feedback (ask the maintainer where, if
     nowhere is declared): the date, the ticket and phase, the review axis, the
     finding, why the instructions did not prevent it, and the change to the
     instructions that would. Brief that specialist with its open entries next
     time. Not every finding is a prompt gap; only the systematic ones.
   - Fix every reviewer's findings, run the gates on the fixes, then ask for
     re-review; a finding several reviewers raised is resolved once.
6. **Commit the phase**, with the working tree clean: fixes applied during the
   phase are committed before it counts as complete, or they are lost when
   branches change.

### 3. System-level check

After the last phase, or after every phase of a risky one (security, the data
model, event or contract shapes), have the whole change assessed in the seat of
the [principal engineer](../principal-engineer/SKILL.md), with the full diff,
the ticket and the plan. It returns findings ranked P0 to P3 and an overall
health with operational readiness. **A P0 always blocks**: nothing proceeds to
completion with one unresolved. Show the report to a person, who approves or
sends the work back to the specialist (a revision cycle). Record the outcome in
the state record. Skip it only for a single-phase change to documentation.

Alongside it, not instead of it, run [staff-review](../staff-review/SKILL.md)
on the ticket's diff: once for every ticket, including each child of an epic as
it is completed, not once per epic and not only at the end. Record its verdict
on the ticket, so whether it was reviewed is answerable from the record.
**Invoking it is mandatory; its verdict is advisory.** Its worst verdict goes to
a person, who decides to fix now, file and ship, or override. It is not a gate:
a gate puts a judgement of taste in every ticket's way and gets routed around,
and an optional review is skipped on exactly the diffs under pressure that most
need it. The branch-level design review in [finalize-pr](../finalize-pr/SKILL.md)
is wanted as well; it catches what only shows once the pieces sit together,
where the per-ticket one catches a problem while the diff is cheap to change.
Its findings become tickets, never scope on the current phase.

### 4. Complete

Run [completion-audit](../completion-audit/SKILL.md) over the integrated
branch, and do not self-certify. A failure means the ticket is not complete:
resolve it or file a tracked follow-up. Then write the completion record, close
out with [finalize-pr](../finalize-pr/SKILL.md), and run a short retrospective:
what worked, what caused friction and why, and what should change in the
agents' instructions, each naming the file to change. A person chooses which to
act on.

## An epic

An epic is a ticket whose children are delivered together on one integration
branch. Enter epic mode only when asked.

- Each child is built on its own branch cut from the integration branch and
  merged back to it. Nothing merges to the main line until all children are
  complete.
- The children form a dependency graph. A child starts only when its
  predecessors are complete and merged, and those in one level run in parallel,
  each in its own copy of the repository. Merge the smallest and most
  foundational first.
- Stops are batched to two: the kickoff (graph, each child's scope, the merge
  order) and the finalisation (the cumulative change and the system-level
  check). A child's completion progresses without a stop unless a reviewer asks
  for revision twice, the system-level check flags a P0 or P1, a
  conflict needs a human call or the integration branch fails its gates after a
  merge. A child whose research finds a scope surprise stops on its own.
- The integration branch is verified with every gate that applies, not the fast
  inner-loop subset, after each merge, because a child that is green alone can
  break the whole.
- Tickets found mid-epic join the graph and must complete before the change
  request.
- Keep an epic state record beside each child's, and report an epic block each
  turn: children by status, the ready set and the gate to open the change
  request.

## State, and what to report

Keep one record per ticket of its phases, the current one, the last action,
its revision count and what is waiting on a person. A new session reads it and
resumes; do not re-run finished phases. Every response reports the current
phase, the last action and the next action.

## Stops

A person decides at: the plan, each phase's commit (unless in an epic),
completion, any scope inversion, any story found unbuilt, and any P0
finding. When nobody can answer, do not wait and do not choose for them: stop
at that point, finish what is independent of it, and end with the questions and
the default you would choose for each.

## Rules

- **Never write the product's code.** Delegate, then check.
- **Evidence from the gate, not from the report.**
- **Scope is frozen once approved.**
- **Never push or deploy beyond what you were given.**
