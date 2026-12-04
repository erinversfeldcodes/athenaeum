---
name: campaign-execution
description: Build the plan a campaign produced, one wave at a time. Each approved wave is one epic whose tickets are built in dependency order under the repository's own gates, with the campaign's bar written into every done-when and a review recorded on every ticket. Use after a campaign's plan has been approved and its tickets filed, or when asked to implement or complete a wave. It adapts the repository's ordinary ticket flow; it does not invent another.
---

# campaign-execution

A campaign ends at a plan, and a plan with no method for building it gets built
unharnessed: continuous pausing, waves reported done that are not, work nobody
can audit. This skill is the method that follows a [campaign](../campaign/SKILL.md).

It is deliberately thin. The repository already has a way to build a ticket and
an epic of tickets: use it unchanged. What this adds is the plan's standard,
written into what the builders are held to, and one source of truth for whether
a wave is finished.

The conventions in [the skills README](../README.md) apply.

## Input

The campaign's plan and its state, and optionally one wave. With no wave, the
first with work left.

## The state decides done

Progress is a command's output, never your judgement or a green test run. The
campaign state names each wave, each wave's epic and each epic's tickets, and
whatever the repository uses to roll it up reports what is finished. If the
repository has no roll-up, derive one from the tickets' states and say how you
did. Never ask a person whether a wave is done, and never assert it yourself.

State files are read first by the next session. A stale one is a defect as
serious as a failing test, so update it at each transition.

## Stops

Run until the wave is complete, stopping only at:

1. **Kickoff, once per wave**: show the dependency graph and each ticket's scope.
2. **Finalisation, once per wave**: the cumulative change and the epic-level
   review, before anything is proposed for merge.
3. A reviewer who asks for revision twice on one ticket, or a conflict whose
   resolution is not mechanical.
4. A discovery that changes the plan's shape, such as a root cause that
   invalidates a wave's premise. Record it, file the ticket, say so, and keep
   building everything it does not touch.

These are not stops: reporting progress, a ticket finishing, a wave finishing
(start the next), a green suite (green is mid-job), or one ticket blocked (mark
what it waits on and take the next ready one).

When nobody can answer at a stop, do not guess and do not wait: stop that wave,
end with the questions and the default you would choose for each, and say what
else was finished.

## Steps

1. **Read the tickets; do not re-derive them.** Confirm every key in the plan
   has a ticket, and each ticket names its predecessors with a reason. A wave
   whose tickets are missing is a failure of the campaign's last stage: file
   them with [create-ticket](../create-ticket/SKILL.md), then continue. Do not
   improvise a breakdown, and never cite a key you have not written.
2. **Check the bar is in every done-when, and add what is missing.** Each box
   names its evidence. For the defect classes campaigns keep finding:
   - the surface **used**, for any change a person can see, since tests do not
     show a surface is reachable;
   - a [mutation probe](../mutation-probe/SKILL.md) on each load-bearing
     assertion, with the failing output quoted;
   - a wiring trace for anything with a pipeline behind it, including a check
     for output that is empty;
   - for a change that adds a gate, check or runner, the failing run of a
     planted violation and the name of what calls it;
   - for a change that deletes, a sweep of every document, story, fixture,
     contract comment, reviewer rubric and agent note that could still name the
     deleted thing;
   - **instance or class**, stated, with the class follow-up named when the
     ticket closes only an instance.
   Anything a ticket's notes call remaining or follow-up is filed, or recorded
   as residue, before the ticket is marked complete. Residue left as prose is
   lost.
3. **Build with the repository's ticket flow**, one epic per wave, the way
   [conductor](../conductor/SKILL.md) describes. Do not write another graph
   scheduler, worktree scheme or review loop. The integration check is the full
   set of gates that apply to the cumulative change (`manifest:gates.*.run`), not
   the fast inner-loop subset, because a branch can be green on the fast subset
   and fail on what it skipped.
4. **Review every ticket as it is built**, with [review](../review/SKILL.md) over
   that ticket's change, and record the verdict on the ticket. It is mandatory
   to invoke and advisory in its verdict: a finding of design concern goes to a
   person, who decides to fix now, file and ship, or override. An unreviewed
   ticket is not done, whatever anyone remembers.
5. **Review each wave by stack as well.** A design review leaves standards,
   idiom, schema and contract shape to the reviewers for each stack, and a
   review that defers to one that never runs removes the axis. Compute the
   components the wave's cumulative change touches (`manifest:components.*.paths`),
   run one stack review per touched component, and record each verdict on the
   epic and in the campaign state. A wave with a touched stack and no recorded
   verdict is not complete.
6. **Start the next wave when this one is complete.** At the end of the last,
   report once: what landed, what each probe proved, what is blocked, and the
   roll-up as evidence.

## Rules

- **Do not rebuild the ticket flow.** If you are writing a graph, a worktree
  scheme or a revision loop, stop.
- **One epic per wave**, with real tickets, never labels.
- **Report faithfully.** A ticket built but not used is in progress, and you
  say what is missing.
- **Never push to a shared branch you were not given, and never deploy to
  production.** Throwaway previews are yours.
