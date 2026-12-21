---
name: wayfinder
description: Plan a chunk of work too big for one agent session as a shared map of decision tickets on the issue tracker, then resolve them one at a time until the way to the destination is clear. Use when a loose idea is too big and foggy to plan in one go.
---

# wayfinder

A loose idea has arrived, too big for one session and wrapped in fog: the way
from here to the **destination** is not visible yet. Wayfinding is about
finding that way, not charging at the destination. This skill charts the way as
a **shared map** on the repository's issue tracker, then works its **decision
tickets** (questions whose resolution is a decision, not slices of a build)
one at a time until the route is clear. The conventions in
[the skills README](../README.md) apply. To plan work whose shape is already
known, use [campaign](../campaign/SKILL.md) or
[to-tickets](../to-tickets/SKILL.md).

The destination varies per effort, and naming it is the first act of charting:
it shapes every ticket. It might be a spec to hand off, a decision to lock
before planning starts, or a change made in place such as a data migration.

## Plan, don't do

Wayfinding is planning by default: each ticket resolves a decision, and the map
is done when the way is clear, with nothing left to decide before someone goes
and does the thing. The pull to just do the work is usually the signal that you
have reached the edge of the map and it is time to hand off. A map's Notes may
override this; absent that, produce decisions, not deliverables.

## Refer by name

Every map and ticket has a **name**: its title. In everything a person reads,
refer to it by name, never by a bare number. A wall of numbers is illegible.
The link rides inside the name; it never stands in for it.

## The map

The map is a single issue on the repository's tracker, labelled as a map, and
is the canonical artefact. Its tickets are child issues of it. Where the map,
its children, the blocking edges and the frontier query live is specific to the
tracker; use the repository's own convention, and when the manifest and the
repository say nothing, keep the map as a Markdown file with one file per
ticket under the repository's plans directory (`manifest:docs.plans`).

The map is an **index**, not a store. It lists the decisions made and points at
the tickets that hold their detail; a decision lives in exactly one place, its
ticket. The map gists and links, and never restates. Open tickets are not
listed: they are open child issues, found by query.

```markdown
## Destination

<what reaching the end of this map looks like: the spec, decision or change
this effort is finding its way to. One or two lines; every session orients to
it before choosing a ticket.>

## Notes

<domain; skills every session should consult; standing preferences>

## Decisions so far

- <closed ticket title>, linked: <one-line gist of the answer>

## Not yet specified

<in-scope fog you cannot ticket yet; it graduates as the frontier advances>

## Out of scope

<work ruled beyond the destination; closed, never graduates>
```

### Tickets

Each ticket is a child issue of the map. Its body is the question, sized to one
session:

```markdown
## Question

<the decision or investigation this ticket resolves>
```

Each ticket carries a label naming its type: `research`, `prototype`,
`grilling` or `task`. These are the only labels a map and its tickets carry;
never a label that authorises work to start, because these are decisions, not
implementation.

A session **claims** a ticket by assigning it to whoever is driving the map,
first, before any work, so concurrent sessions skip it. An open, unassigned
ticket is unclaimed.

Blocking uses the tracker's native dependency relation where it has one, so the
frontier renders in the tracker's own view; otherwise a "Blocked by" line in
the body. A ticket is **unblocked** when every ticket blocking it is closed; the
**frontier** is the open, unblocked, unclaimed children, the edge of the known.

The answer is not part of the body; it is recorded on resolution. Assets made
while resolving a ticket are linked from the ticket, not pasted in.

## Ticket types

Every ticket is either **human in the loop** (worked with a person who speaks
for themselves) or **unattended** (driven by the agent alone). A human-in-the-
loop ticket resolves only through that live exchange; the agent never stands in
for the person's side of it (a grilling agent that answers its own questions
has broken this). When nobody can take part, leave it unresolved and say it is
waiting for a person.

- **Research** (unattended): reading documentation, third-party interfaces or
  local resources to surface a fact a decision waits on. Resolved by
  [research](../research/SKILL.md). It always blocks a grilling ticket where the
  findings are discussed. Use when knowledge from outside the working directory
  is needed.
- **Prototype** (human in the loop): use [prototype](../prototype/SKILL.md), and
  link the prototype as an asset. Use when "how should it look" or "how should
  it behave" is the key question.
- **Grilling** (human in the loop): conversation, and the default. Use
  [grilling](../grilling/SKILL.md) and
  [domain-modeling](../domain-modeling/SKILL.md).
- **Task** (either): manual work that must happen before a decision can be made:
  nothing to decide, prototype or research, but the discussion is blocked until
  it is done (signing up for a service so its interface can be judged,
  provisioning access, moving data so its shape can be seen). The one type that
  does rather than decides, and it earns its place by unblocking a decision.
  The agent drives it alone where it can; otherwise it hands the person a
  precise checklist. Resolved when the work is done; the answer records what was
  done and any resulting facts later tickets depend on, never a secret itself,
  only where it is kept.

## Fog of war

The map is deliberately incomplete: do not chart what you cannot yet see.
Beyond the live tickets lies the **fog of war**: decisions and investigations
you can tell are coming but cannot pin down because they hang on open
questions. Resolving a ticket clears the fog ahead of it, graduating whatever
is now specifiable into new tickets, one at a time, until the way is clear and
no tickets remain.

**Not yet specified** is where that dim view is written down: the suspected
question and the area to revisit. Write it as loosely or fully as the view
allows; it doubles as a signpost for collaborators.

**Fog or ticket?** The test is whether you can state the question precisely
now, not whether you can answer it now. Ticket when the question is sharp, even
if blocked. Not yet specified when you cannot phrase it that sharply. Do not
pre-slice the fog into ticket-sized pieces: it is coarser than a ticket, and a
patch may graduate into several tickets or none. It excludes what is already
decided, already a live ticket, or out of scope.

## Out of scope

Fog gathers only toward the destination. The destination fixes the scope, so
work beyond it is out of scope, not fog, and goes in its own section: work you
have consciously ruled out of this effort. It never graduates; it returns only
if the destination is redrawn, and then as a fresh effort.

When an existing ticket turns out to sit past the destination, close it and
leave one line under Out of scope: the gist and why, linking the closed ticket.
It stays out of Decisions so far, which records the route actually walked.

## Invocation

Two modes. Either way, **never resolve more than one ticket per session**,
except research tickets.

### Chart the map

Given a loose idea:

1. **Name the destination.** Use [grilling](../grilling/SKILL.md) and
   [domain-modeling](../domain-modeling/SKILL.md) to pin down what this map is
   finding its way to. The destination fixes the scope, so it is settled first.
2. **Map the frontier.** Grill again, breadth-first this time: fan out across
   the space, surfacing open decisions and the first steps takeable now. If this
   surfaces no fog (the way is already clear and the journey fits one session),
   no map is needed: stop and ask how to proceed.
3. **Create the map**: Destination and Notes filled in, Decisions so far empty,
   the fog sketched into Not yet specified.
4. **Create the tickets you can specify now** as children of the map, then wire
   the blocking edges in a second pass (tickets need identifiers before they can
   reference each other), writing cross-references with real identifiers. What
   you cannot yet specify stays in the fog.
5. **Start the research tickets.** For each research ticket just created,
   resolve it with [research](../research/SKILL.md), apart from the main task
   if the runtime allows, capturing findings on a throwaway `research/<name>`
   branch with a pointer from the ticket. Open no pull request for it; it is
   never merged.
6. Stop. Charting is one session's work and resolves nothing by hand.

### Work through the map

Given a map: a ticket is optional; without one, you pick the next decision.

1. Load the map: the low-resolution view, not every ticket body.
2. Choose the ticket. If one was named, use it; otherwise take the first
   frontier ticket in order. If none remain, ask how to turn Not yet specified
   into tickets: the map is not done until it is empty. Claim it before any
   work.
3. Resolve it as the type its label names; read the label, since the body never
   states the type. Zoom as needed: fetch the full body of any related or closed
   ticket on demand, and use whichever skills the Notes name.
4. Record the resolution: post the answer as a resolution comment, close the
   ticket, and add a pointer under Decisions so far.
5. Add newly surfaced tickets (create, then wire); graduate any fog the answer
   made specifiable, clearing each graduated patch from Not yet specified so it
   lives only as its new ticket. If the answer shows a ticket sits beyond the
   destination, rule it out of scope. If the decision invalidates other parts of
   the map, update or delete those tickets.

Other sessions may run unblocked tickets in parallel, so expect the tracker to
change under you.

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
