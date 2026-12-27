---
name: staff-review
description: An advisory design review of a change, from the seat of a senior engineer who is not the author: is the design simple, deep and legible, and does a passing test mean anything. Mutation-probes the change's new tests and, for a user-facing change, uses the result as a person would. Use when a design-level second opinion is wanted on a diff, branch or pull request, or as a last look before a change is opened for merge. It complements the stack and requirements reviews and never replaces them.
---

# staff-review

A second opinion on design and taste, given after the checks that decide
correctness have had their say. It is advisory: it returns a verdict and a
report, and a person decides what to do with it. It never blocks a change and
never edits one.

It is run in the [staff engineer](../staff-engineer/SKILL.md)'s seat: its tone,
the order in which values win, the bug-catching ladder, the evidence standard,
using the software yourself, the four registers and its rules all apply here
and are not restated. The conventions in [the skills README](../README.md)
apply.

## What it is for

Two questions, and no others.

- **Is the design right?** Do modules hide their complexity behind small
  interfaces, or leak it? Is the code legible to someone who did not write it?
  Is there less of it than there could be? Could a mistake like this one have
  been caught higher on the ladder? Is there a simpler way, and what does the
  author's way cost against it?
- **Does passing mean anything?** The question about tests is not whether they
  pass but whether they would fail if the behaviour broke.

Everything else has an owner: requirements and the ticket belong to
[review](../review/SKILL.md) and [completion-audit](../completion-audit/SKILL.md);
a stack's idioms belong to that stack's lens. Cite them, do not redo them.

## Input

A branch, a pull request or a commit range. With nothing given, the current
branch against the repository's default branch. Pin the review to one commit
and say which.

## Steps

1. **Load the context.** The ticket or tickets the change implements, the plan
   if there is one, and the repository's goals (`manifest:docs.goals`) and
   architecture (`manifest:docs.architecture`) when declared. Read the whole
   diff, then the code around it: a change is judged in the module it lands in.

2. **Check that the owners of the other axes ran.** Name the components the
   diff touches (`manifest:components.*.paths`). For each, did the stack lens
   (`manifest:components.*.pack`) review this commit? Deferring an axis to a
   review that never happened is how the axis disappears. If a lens did not
   run, say so as a finding, naming the components, and do not let the verdict
   rest on it.

3. **Read for design.** For each significant unit the change adds or reshapes,
   say what its interface hides and what it makes callers know. Look for
   shallow modules (an interface as large as its implementation), duplicated
   decisions, names that describe how and not what, state that can be wrong by
   construction, and error handling that is a comment.

4. **Probe the new tests.** For each test the change adds or alters that
   carries weight, break the behaviour it guards and see whether it fails, using
   [mutation-probe](../mutation-probe/SKILL.md). A survivor is a finding with
   the fault and the assertion that would have caught it. Probes are the only
   edit you may make, and none is left behind.

5. **Use it, if it is user-facing.** Where the change shows something to a
   person, use it as the persona says, and look at the neighbouring surfaces the
   change did not touch: does this one belong with them?

6. **Hold the evidence standard** of the persona. A finding with no evidence is
   an impression: look, or drop it.

7. **Scope-lock.** Trouble in old code the diff merely touches is a candidate
   for a follow-up ticket, not a finding, unless the diff deepens it.

8. **Return the report.**
   - A verdict: **LGTM**, **LGTM with notes**, or **design concerns**.
   - What is good, named specifically, so it is kept.
   - Findings, each in one of the persona's registers (compounding,
     structural, legibility, taste), with its principle, evidence and a sketch
     of the better shape.
   - One question for the author, the one whose answer would most change the
     review.

   Findings that exceed this change's scope go to
   [verify-and-followup](../verify-and-followup/SKILL.md) as follow-up tickets.

## Rules

- **Advisory only.** Even design concerns end in a person's decision, and that
  decision is recorded either way. The persona's other rules apply.
- **Say what you did not cover.** A review that read half the diff says so.
