---
name: create-ticket
description: Write a ticket into the repository's tracker once its scope is known, with the sections a builder and a checker need, a way to prove each behaviour, and the done-when boxes that stop related artefacts going stale. Use when a request, a campaign finding or a discovery needs a tracked home. Refining the request and scoping it come first, in refine and scope-request; this skill is what is distinct about writing the ticket down.
---

# create-ticket

A good ticket is mostly investigation and scoping, and writing it is the easy
part. So do not start here. Start with [refine](../refine/SKILL.md) when the
request is not yet specific, and [scope-request](../scope-request/SKILL.md) to
right-size it and settle what is in and out. This skill takes what they
produce and adds what is distinct.

The conventions in [the skills README](../README.md) apply.

## Steps

1. **Have a scope.** The goal, the surfaces affected, the story it serves (or
   an explicit "none" and why it can still be validated), what it depends on and
   whether it should be split. If it should be split, propose the split and
   create the first ticket only. One concern per ticket: a second concern found
   while scoping is its own ticket, not a larger one.
2. **Use the repository's ticket template and tracker.** Fill each section it
   asks for. Name the component or components affected from
   `manifest:components`, and derive the working branch from
   `manifest:branch.template` if the repository declares one. Do not guess at
   the roadmap: if the request cites a story or a phase you cannot find
   (`manifest:docs.stories`), ask, and do not invent one.
3. **Give every behaviour a way to be proven.** For each behaviour the ticket
   asks for, say how it will be shown to work. Where a browser test is the wrong
   tool (a backend-only change, a security invariant, a change to the build
   itself), that is not a reason to skip proof: name a test or a live run that
   reaches the state the way a real user or caller would. A behaviour with no
   proof is either a listed gap or an explicit "not applicable" with a reason.
   Story-less does not mean test-less.
4. **Write the done-when from measurable conditions**, each box naming the
   evidence that will tick it. Include "each behaviour has its proof" and "the
   test audit shows no gap" as boxes.
5. **Add the boxes the shape of the change demands**, because related artefacts
   go stale silently:
   - it deletes a module or a symbol: a search of the documents
     (`manifest:docs.architecture`, `manifest:docs.decisions`) and the tests finds no reference, or every one found is
     updated;
   - it adds a route or a page: how a person reaches it is added, or the
     decision that it is address-only is recorded;
   - it builds or removes a storied feature: the mapping of stories to code
     (`manifest:docs.mapping`) is updated in the same change;
   - it adds a gate, a check or a runner: the failing run of a planted violation
     is quoted, and what calls the runner is named.
   Label the ticket **instance or class**. If it fixes one instance of a wider
   class, the done-when names the ticket that closes the class.
6. **Present the draft and stop.** Show the title, the scope decision, the
   audit result (counts and the two or three gaps that matter) and who or what
   it is assigned to. It enters the backlog only when a person approves it.

## Rules

- **Never invent a test name in the audit.** Cite a real test or mark the gap.
- **Never approve your own ticket or begin the work.** Approval is a person's.
- **When nobody can answer**, end with the draft, the questions and the default
  you would choose for each, as the conventions say.
