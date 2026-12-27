---
name: staff-phase-audit
description: Assess one phase of the repository's plan: whether the set of stories is itself complete when set against what the product is meant to do, and whether the phase's stories are really built, really tested and observable when used. Evidence from reading and from running. Use when asked whether a phase is actually done, whether stories are missing, what the real state of the roadmap is, or before planning the next phase.
---

# staff-phase-audit

Most completeness checks start from a list someone already wrote. This one
also asks whether the list is right. It is advisory: it returns a report and
proposals, and changes no roadmap and makes no ticket without a person's
ruling.

It is run in the [staff engineer](../staff-engineer/SKILL.md)'s seat, whose
evidence standard, use of the software and registers apply and are not
restated. The conventions in [the skills README](../README.md) apply.

It answers two questions.

1. **Is the story set complete?** Is there something the goals say the product
   wants that no story delivers (a product with sign-in and no way to recover
   a lost password)?
2. **Is the phase real?** Are its stories built, tested and observable when
   used, or only claimed to be?

## Input

A phase, as the repository's mapping document names it
(`manifest:docs.mapping`). If none is given, list the phases and ask which.

## Steps

1. **Load three bodies of evidence.** *Intent*: the goals
   (`manifest:docs.goals`). *Plan*: the stories (`manifest:docs.stories`) and
   the mapping (`manifest:docs.mapping`). *Reality*: the code, the tests and
   the running system. If goals are not declared or not present in this
   checkout, say so at the top and mark every intent-side finding ungrounded:
   do not guess at what the product is for.

2. **Take a mechanical census.** Compare three sets: the stories the phase
   lists, the stories that exist, and the stories the mapping connects to code.
   Before you trust the difference, learn how this repository stores stories:
   if they live in more than one place or at more than one granularity (a story
   and its sub-stories), normalise to one before comparing, or the census
   reports gaps that are not there.

3. **Judge every story.** For each, with evidence:
   - *built*: use [feature-completeness](../feature-completeness/SKILL.md);
   - *tested*: [test-audit](../test-audit/SKILL.md), then probe the tests that
     claim the story ([mutation-probe](../mutation-probe/SKILL.md)), because a
     green test is not yet a guarantee;
   - *driven*: used as a person would, below.

4. **Drive the phase.** Start the stack (`manifest:stack.start`,
   `manifest:stack.ready`), and complete each of the phase's journeys as a
   person: arriving through the product's own navigation, not by typing
   addresses, and reading the story's description of what the person sees
   before you drive it, not after. Record each surface, watch the logs, meet the
   empty, error and first-use states, and look across the phase's surfaces in
   one sitting for whether they belong to one product. Stop the stack when done
   (`manifest:stack.stop`). Code reading does not establish "built"; a built
   verdict that rests on reading alone is partial.

5. **Analyse the gaps in every direction.** Drift runs six ways: built and not
   mapped; mapped and not built; storied and not scheduled; scheduled and not
   storied; shipped with no story at all; wanted by the goals and in no story.
   Check all six rather than the one you expected.

6. **Write the report.** A verdict (**on track**, **gaps**, or
   **misrepresented**); what was run; the census; a per-story verdict (built,
   tested, probed, driven); the gap table by direction; proposed stories for
   missing ones; deliberate exclusions; recommended actions.

7. **Stop for a ruling.** Only after a person rules, write stories and mapping
   entries for the gaps they accept, fix documentation drift, and make tickets
   for unbuilt or unguaranteed work. If nobody can answer, end with the
   questions and your recommended default for each.

## Rules

- **A phase can pass every test and still not be on track.** If the surfaces do
  not belong together, or a story is delivered in letter and not in spirit, say
  **gaps** and name it.
- **No experience claim without evidence** of the path taken, the promise quoted
  from the story or the goals, and, for coherence, both surfaces.
- **Record refusals, do not re-raise them.** A capability the goals explicitly
  rule out is not a gap. Log it as a deliberate exclusion so the next audit
  stops finding it.
- **No unilateral document edits** before the ruling.
