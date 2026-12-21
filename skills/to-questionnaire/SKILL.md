---
name: to-questionnaire
description: Turn a decision you cannot fully answer into a questionnaire for someone else to fill in, asynchronously or together in a meeting. Use when the answer is held by a person other than the one you are working with.
---

# to-questionnaire

Turn something the person cannot answer alone into a **questionnaire**: a
Markdown document they hand to one other person, who fills it in on their own
time or together in a meeting. The recipient holds knowledge the person lacks;
the questionnaire pulls it out. The conventions in
[the skills README](../README.md) apply.

**Grill the send, not the subject.** Interview the person only about the send,
which they can always answer: who it goes to, and what they need back. The
questions in the document then target the gap between what the recipient knows
and what the person needs.

## Steps

1. **Who is it going to?** Ask, in one exchange, the recipient's role,
   expertise, and relationship to the person. This fixes the tone and how much
   context the document must carry. Done when you know who the recipient is and
   what they know that the person does not.
2. **What do you need back?** Ask, in one exchange, the specific decisions or
   facts the person cannot resolve alone. Done when you have a concrete list of
   what the person must be able to do or decide afterwards.
3. **Write the questionnaire** from the template below, aimed at the gap from
   steps 1 and 2. Write it to `to-questionnaire-<slug>.md` in the working
   directory (slug from the topic) and report the path. Done when the file
   exists and every item named in step 2 is covered by a question.

If nobody can answer steps 1 and 2, end with those two questions and your
recommended answers instead of writing the document.

## Document structure

Frame it as a discovery questionnaire: the person lacks context, the recipient
holds it. Order questions most-important-first, since asynchronous means you
may get only one pass, and group them under `##` headings by theme once there
are more than a handful.

```markdown
# <Questionnaire title>

**Purpose:** why this questionnaire exists and the decision riding on it.

**From:** <the person>, **To:** <the recipient>, **How your answers will be
used:** <where they go>

## Context

One paragraph orienting a recipient who was not in the person's head. Enough to
answer well, not a page.

## How to answer

Deadline and rough effort. Partial answers and "I don't know" are useful: flag
anything you are unsure of rather than skipping it.

## <Theme heading>

One section per theme. Under each, its questions, most-important-first. Every
question is one idea, never compound, with an answer stub directly beneath, and
a one-line "why this matters" only where the question could be misread or
invite a throwaway answer.

### What load is the system expected to handle at launch?

Why this matters: it decides whether we provision for burst traffic now or
defer it.

>

## Anything else?

A closing catch-all: anything we did not ask that we should know?
```

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
