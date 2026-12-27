---
name: campaign
description: Survey a whole repository, or a named part of it, against what it is for, and produce one sequenced remediation plan with its tickets filed. The plan clusters findings by root cause and orders them into waves that respect dependencies. Use when asked for a plan to bring a codebase up to standard, before a large refactor or a new phase, or when the same defect keeps appearing in unrelated places. It produces a plan and tickets, never changes to the product.
---


# campaign

A review ends at a local verdict. A campaign runs many of them across the
repository and then does what no single one can: it notices that five findings
in five places are one cause, and orders the fixes so that none is built on
something about to be deleted.

The result is a plan and the tickets that carry it. Building them is
[campaign-execution](../campaign-execution/SKILL.md). Handing over a plan as
prose, or as labels no tracker knows, leaves someone to carry it by hand, so the
last stage files real tickets.

It is run in the [staff engineer](../staff-engineer/SKILL.md)'s seat, whose
tone, values, ladder, evidence standard, registers and rules apply and are not
restated; its frame and sequencing follow the
[principal engineer](../principal-engineer/SKILL.md)'s planning principles. The
conventions in [the skills README](../README.md) apply, in particular "When
nobody can answer".

## Input

An optional scope: some components, or everything. And what the campaign is in
service of. A campaign with no governing goal produces a wish-list that is
ignored, so if none is given, derive a candidate from `manifest:docs.goals` and
`manifest:docs.architecture` and confirm it.

## One stop

A campaign runs its stages in order and does not stop between them. There is
exactly one stop: presenting the plan, before any ticket is created. Filing the
tickets then runs on approval without another check-in.

- Do not ask which subset to survey. The inventory defines the scope. If the
  budget forces a cut, survey in order of how much the rest depends on a
  surface, and say what was cut in the coverage table.
- Do not report interim progress and wait. Interim output is for a finding that
  changes the plan, and even then you continue.
- Anything reversible and local (starting the repository's stack, probing and
  reverting) needs no permission.
- A blocker is not a stop. Record it as a finding, find the cheapest route
  round it, mark what it blocked and say why. Only a blocker that makes the
  whole campaign impossible ends it.
- When nobody can answer and the one stop cannot be made, end with the plan as
  drafted, the questions and the default you would choose for each.

Keep state in a file and update it as you go. A campaign is larger than one
working session, and it must resume from what is written down.

## Stages, and when each is done

A stage is done when its criterion is met, not when you feel finished.

| Stage | Done when |
|---|---|
| **0 Frame** | One sentence of what the campaign serves, the document it comes from and the ordering principle it implies, written down. Earlier campaigns' plans, exclusions and open residue are read, and anything now due joins the frame. |
| **1 Inventory** | Every surface in scope is listed, tagged in scope or context, with a count. Every in-scope surface has been used, not only read, and has a verdict, including the ones that were fine. Blocked ones say why. "N of M driven" is computable. |
| **2 Absence** | What nobody wrote has been looked for: stories with no code, code with no story, intent in the goals documents that no story covers. Each is written up as a story or recorded as a deliberate exclusion. |
| **3 Reconnaissance** | Numbers exist for each inventory: components and their boundaries, tests and their coverage, dead code, drift between documents and code. Every claim that a thing is built is checked against code with a location. |
| **4 Deep passes** | One review per bounded part, each briefed with what stage 1 observed there. Every serious candidate has been read and run. Each load-bearing test claim has a [mutation probe](../mutation-probe/SKILL.md) with its output. |
| **5 Synthesis** | Every finding belongs to a root cause. Each root lists its symptoms as its acceptance criteria and says what fixing it buys. A flat list of findings means this stage is not done. |
| **6 Sequencing** | Every accepted root sits in a numbered wave, each wave naming the rule that placed it, with size and dependencies. |
| **7 Present** | The one stop. The plan and its state are written; nothing is filed yet. |
| **8 File and hand over** | Every wave is an epic and every item a ticket, written through [create-ticket](../create-ticket/SKILL.md), each citing its predecessors by key and reason. |

Stage 1 comes first and nothing else starts until it is done, because it aims
the rest: brief each later reader with what you saw in its part, not with a
generic request. A partial survey done late produces confidently wrong
conclusions; an unvisited surface caps every verdict about it at partial.

## Method that matters

- **Use the thing before you judge it**, as the persona says: first, every
  surface, from the inventory. A review of code alone finds what the code says,
  not what the product does.
- **Cluster, do not list.** Concatenating each part's findings is not a plan. A
  root cause with its symptoms, and what fixing it is worth, is.
- **A count has its members written down.** "About eighteen endpoints have no
  caller" is a list. Each member ends the campaign filed, excluded or recorded
  as residue, never as prose.
- **Instance or class.** Every ticket says which it closes. An instance-only
  ticket names the ticket that closes the class.
- **A guard must prove it can fire.** A ticket that adds a gate, a check or a
  runner quotes the failing run of a planted violation in its done-when, and
  names what calls the runner.
- **Sequence deliberately**, in the order the planning principles give
  (deletions, contracts, guarantees first), with two refinements a campaign
  needs: only guarantees the work keeps go first, and a test is raised to a
  better level before the tests it replaces are retired.
- **Coverage honesty.** State what was surveyed, used, probed and skipped. A plan
  that implies completeness it lacks is dangerous, where an incomplete one that
  declares its edges is merely incomplete.
- **Delegate the independent parts.** Inventories and per-part reviews can run
  at the same time. Using the product, and synthesis, cannot: one needs one
  continuous sitting and the other needs every finding in one head. Probes
  change the working tree, so run them one at a time or in separate worktrees,
  and give any scratch file a name that says who made it and why.

## Filing

Every number in the plan is a ticket you wrote. Never cite a key that has no
ticket behind it, and never emit labels such as "G1" that no tracker reads.

Write the bar into every done-when, with the evidence each box will name: the
surface used for any user-facing change, a mutation probe for each load-bearing
assertion, a wiring trace for anything with a pipeline behind it, and, for a
change that deletes, a sweep of every place that could still name the deleted
thing (the architecture, decision and mapping documents, the stories, test fixtures,
contract comments, the reviewers' own rubrics, and the notes an agent reads
before it reads anything else).

Each ticket is reviewed as it is built, with [review](../review/SKILL.md). The
invocation is mandatory and the verdict is advice: a gate would put a judgement
of taste in every ticket's way, and an optional review is the one skipped on the
diffs that need it. The verdict is recorded on the ticket.

## Rules

- **Plan and file; never change the product.** Probes are the exception and are
  always reverted and shown clean.
- **No governing goal, no campaign.**
- **Hand over to [campaign-execution](../campaign-execution/SKILL.md)**, with
  the plan, the epics in dependency order and each epic's tickets.
