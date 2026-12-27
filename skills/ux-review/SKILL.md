---
name: ux-review
description: Review a change's user-facing work from the user's side, by using it running, not by reading its source - does the rendered experience deliver what its stories promise, does every journey complete with a way in and a way on, does it work on a phone and with only a keyboard, and does its copy and look hold the product's register. Returns approved, needs revision or failed. Use when a ticket changes anything a person sees or does, alongside the stack and requirements reviews, which judge the code.
---

# ux-review

The stack lens asks whether the interface code is right. This asks whether the
experience is: whether a real person, arriving the way people arrive, gets what
the stories describe. It reviews one change's rendered output against that
change's stories. Judging the whole product's coherence across surfaces belongs
to the [staff engineer](../staff-engineer/SKILL.md).

The conventions in [the skills README](../README.md) apply.

## What it needs

- The ticket and every story it claims (`manifest:docs.stories`). A story's
  description of what the person sees (its copy, labels, states, colours,
  transitions) is the specification, and it is checkable.
- What the product is for and the register it speaks in
  (`manifest:docs.goals`), and the repository's design system where it has one
  (tokens, a style sheet, a component library).
- The running application: `manifest:stack.start`, then `manifest:stack.ready`,
  and the journey where one is declared (`manifest:stack.journey.run`). If it
  cannot be run, say so at the top of the report: a verdict reached without
  using the software rests on recordings or captures someone else made, and it
  says whose.

Read every story before using the change, not after, or you will rationalise
what you saw.

## Axes

### 0. Story fidelity (blocks)

For every story the ticket claims, compare what the story says the person sees
with what is rendered. Check each specific detail: copy, button labels, the
state shown for success, for a duplicate and for a refusal, animations and
transitions. A detail that is missing or contradicted is a finding. This axis is
the ground truth; the others serve it.

### 1. The journey completes

Trace each journey as a person would.

- **Entry**: how does the person get here? Is the way in discoverable from
  navigation, or only by knowing the address?
- **Happy path**: can they reach their goal with no dead end?
- **Error paths**: when something goes wrong (the network, a validation error,
  a refusal), do they understand what happened and what to do next? Are the
  messages human and helpful, not technical?
- **Exit**: when they finish, where are they? Is there a clear next action, or
  does the flow stop dead?
- **Interruption**: if they leave mid-flow, is their state kept or lost, and is
  that acceptable?

### 2. Small screens

- The layout works at the width of a small phone (about 375 pixels) and of a
  tablet (about 768 pixels).
- Touch targets are at least 44 by 44 pixels.
- Text is readable without zooming.
- The surface's central content still means something on a narrow screen
  (wraps or scrolls deliberately, not by accident), and overlays work there
  (full screen where they should be, dismissible by the expected gesture).

### 3. Accessibility as experienced

The stack lens checks labels and keyboard handling mechanically. This judges
the experience.

- Read the labels aloud as a screen reader would. Do they make sense, in a
  sensible order?
- Do the whole flow with only the keyboard. Is it possible, and is it bearable?
- Are focus indicators visible and designed, not browser defaults left by
  accident?
- Does body text meet contrast of at least WCAG AA against its background,
  including the product's muted or textured backgrounds?
- Where an alternative view is offered for access, is it genuinely useful or an
  afterthought?

Where a requirement is about keyboard use, colour or layout at a width, the
evidence is a browser, not a simulated document: a test environment with no
layout, focus or colour scheme cannot show it.

### 4. Tone and look

- **Copy**: does it speak in the register the goals describe? A message that
  reads as a status code where the product promises warmth is a finding.
- **Errors**: are refusal and failure states gentle and clear?
- **Visual consistency**: does the new work use the design system (its tokens,
  type, spacing, colours) and match the surfaces around it? A hard-coded value
  that duplicates a token is a finding with a place.
- **Motion**: do transitions serve the product's model, or only decorate? Are
  they smooth?
- **Empty states**: do they encourage and guide toward the first action, or
  confuse?
- **Density**: is the right amount on screen, neither overwhelming nor sparse?

### 5. Polish (advisory)

The small things that separate "it works" from "I want to use this": does the
key step feel like a conversation or a form, does completing an action feel
satisfying, would you show it to someone who cares about what the product does?

### 6. Comparison (advisory)

How do comparable products handle this same flow? What do they do better, what
does this do better or differently in a way that serves its goals, and is there
a pattern from outside the domain that would serve it?

## Steps

1. Load the ticket, its stories, the goals and the design system.
2. Start the application and use each journey the ticket names, end to end,
   arriving through navigation. Capture what you see; the captures are the
   evidence.
3. Repeat at a small-phone width and a tablet width.
4. Repeat with only the keyboard, and read the labels as a screen reader would.
5. Read every piece of copy and every state for tone.
6. Look at how two or three comparable products handle the flow.
7. Write the report. Do not edit the code, the ticket, the plan or any state
   record.

## Report

```
## UX review: <ticket>, at <commit>

### Verdict: approved | needs revision | failed

### Story fidelity
For each story: matched (details confirmed), missing, contradicted.

### Journey
Entry, happy path, error paths, exit, interruption: each with what you did and saw.

### Small screens
Phone width, tablet width, touch targets, central content, overlays.

### Accessibility as experienced
Screen-reader order, keyboard-only, focus, contrast, alternative views.

### Tone and look
Copy, errors, visual consistency, motion, empty states, density, with examples.

### Polish

### Comparison

### Required revisions
Each says what the person should see or be able to do instead.

### Notes
Advisory observations and ideas for later.
```

Every finding names how to reproduce it, the capture of what was there, and the
promise it is measured against.

## Verdict

- **Approved**: every claimed story is delivered as written, every journey
  completes, it works on a small screen and with the keyboard, and the tone
  holds. Nothing leaves a person stuck.
- **Needs revision**: specific problems that would confuse or frustrate a real
  person: missing copy, a broken layout on a phone, a dead end, a technical
  error message.
- **Failed**: a person cannot reach the goal a story states, or the register
  is wholly wrong for the product.

Axes 0 to 4 can each require revision. Polish and comparison never do.
