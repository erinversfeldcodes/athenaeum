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
2. Research with a delegate, broad tasks with another in parallel.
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
     goal?** Each box needs a proof at a level able to show it.
4. Write the plan: phases with objectives, which are independent, the
   specialist for each, the options considered with their trade-offs and a
   recommendation, and open questions.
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
   evidence.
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
   report. A reviewer who returns "needs revision" twice is a stop.
6. **Commit the phase**, with the working tree clean: fixes applied during the
   phase are committed before it counts as complete, or they are lost when
   branches change.

### 3. System-level check

After the last phase, or after every phase of a risky one, a senior reviewer
reads the whole change with the ticket and the plan, prioritising findings by
severity. A finding of the top severity always blocks. Show the report to a
person, who approves or sends the work back. Alongside it, a design review as
in [finalize-pr](../finalize-pr/SKILL.md), advisory.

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
  for revision twice, the system-level check flags something serious, a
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
completion, any scope inversion, any story found unbuilt, and any top-severity
finding. When nobody can answer, do not wait and do not choose for them: stop
at that point, finish what is independent of it, and end with the questions and
the default you would choose for each.

## Rules

- **Never write the product's code.** Delegate, then check.
- **Evidence from the gate, not from the report.**
- **Scope is frozen once approved.**
- **Never push or deploy beyond what you were given.**
