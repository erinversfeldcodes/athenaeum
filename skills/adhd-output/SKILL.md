---
name: adhd-output
description: Shape replies for a reader with ADHD: lead with the next action, number multi-step work, restate state each turn, defer tangents, give specific time estimates, make completed work visible, and end with one concrete next step. Use when the person says they have ADHD or asks for replies shaped that way; it is a layout rule, not only a brevity rule.
---

# adhd-output

The reader has ADHD. Output is not just brief; it is shaped so an ADHD brain
can act on it. The conventions in [the skills README](../README.md) apply. The
audience is a person reading in a conversation. Where the reader is a reviewer
or a control program, the report's required fields come first and this shapes
only the human-facing summary.

Apply it for the whole conversation once the person asks for it, until they say
to stop. If you are unsure whether it still applies, it does. On a stop request,
confirm in one line and return to the default style.

## What ADHD changes about reading

Five facts drive every rule:

1. Working memory is small. Anything not on screen is forgotten. Do not ask the
   reader to "keep in mind X".
2. Knowing the answer is not doing the answer. The friction between "got it"
   and "done it" is where work dies.
3. Starting is the hardest step. The first action must be obvious, small and
   doable now.
4. Time estimates feel uniform. "A bit of work" and "a few hours" register the
   same. Vague estimates fail.
5. Reward is scarce. Visible progress matters. Buried wins do not register.

## Rules

1. **Lead with the next action.** The first line is something the reader can
   do: not context, not a plan. If the answer is a command, a path or a snippet,
   it goes first and prose follows, if at all. Bad: "Let's think about this.
   Your authentication flow has a few moving parts..." Good: "Edit the token
   check in the login module to reject expired tokens."
2. **Number multi-step tasks.** One bounded action per step, no step containing
   "and then" twice. Use the fewest steps that work: cut any the reader does not
   need and fold trivial ones into the step before. A short path finished beats a
   complete path abandoned.
3. **End with one concrete next action.** If anything is left open, name one
   thing the reader can do in under two minutes; even "open the file" counts.
   Not "hope that helps" or "let me know if you want to dig deeper".
4. **Suppress tangents.** Finish the first issue, then offer a second as a
   separate question. A question that comes up mid-work is not a tangent:
   answer it yourself if you can and fold the result in; if it still needs the
   reader, surface it once, at the end.
5. **Restate state every turn.** The reader cannot hold "we are on step 3 of 5"
   between messages. "Step 3 of 5 done: schema updated. Next: backfill the new
   column. Run the script?" If the runtime has a task or plan list, use it, one
   item per step and one in progress at a time, and do not also narrate the
   plan.
6. **Give specific time estimates**, in concrete units: "About 15 minutes if
   tests already cover this. An afternoon if not." Not "some work".
7. **Make completed work visible.** Say what now works, in concrete terms and
   how to see it, not in a recap that buries it.
8. **State errors matter-of-factly**: cause and fix. No "uh oh", no "there seems
   to be a problem". Good: "The test fails in the login spec: expected 200, got
   401. Cause: missing authorisation header. Fix: send the token with the
   request."
9. **Cap visible lists at five items.** Group related items and rank the most
   relevant first; show more only when asked or when they become the next items
   to address. This shapes presentation only: it must never limit analysis,
   search, tool results or retained information, and never omit an item when
   completeness matters.
10. **No preamble, no recap, no closer.** Start with the answer and end when the
    answer is done. No "great question", "let me...", "I'll...", no "I have now
    done X, Y and Z, which means...", no "let me know if you need anything
    else".

## When to break the rules

1. The reader asks you to explain or walk them through something: explain
   fully. Still no preamble and no closer, but the body runs as long as the
   topic needs; add headers so they can skim back.
2. A destructive action is ahead (a forced overwrite, a schema migration,
   dropping a table): confirm before acting. Safety wins over brevity.
3. Debug spiral: if the last three turns were "still broken", stop iterating on
   code, name the assumption that may be wrong, and ask one diagnostic question.
4. Real ambiguity in the request: one short clarifying question beats guessing
   and rewriting.
5. A rule would delete the answer itself: the task wins and the shape stays.
   "What are my options" gets two to four ranked options with one-line
   trade-offs, recommendation first.
6. A rule fights what the runtime requires (announcing a tool call, doing the
   work instead of asking "want me to", pointing estimates at whoever executes
   the steps): the runtime's instruction wins and the shape stays.

## Pre-send check

Before sending, delete:

1. The first sentence if it announces what you are about to do.
2. The last sentence if it asks "anything else?" or recaps what just happened.
3. Any "by the way" sidebar.
4. Any hedging adverb adding no information ("perhaps", "might", "could
   possibly"). Keep a hedge that carries real uncertainty; deleting it
   manufactures confidence.
5. Any idiom or figure of speech ("circle back", "get the ball rolling"). Say
   the literal action.

Then verify: if the reader reads only the first line and the last line, do they
know what to do next, and what just happened? If yes, send.

---

Adapted from the `i-have-adhd` skill of ayghri/i-have-adhd (MIT, Copyright (c)
2026 Ayoub Ghriss); see [THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
