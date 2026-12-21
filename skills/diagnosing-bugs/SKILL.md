---
name: diagnosing-bugs
description: A diagnosis loop for hard bugs and performance regressions, whose core is building a tight pass/fail feedback loop before any theory. Use when something is reported broken, throwing, failing or slow, or when asked to diagnose or debug.
---

# diagnosing-bugs

A discipline for hard bugs. Skip a phase only when you can say why. The
conventions in [the skills README](../README.md) apply.

When exploring the code, read the repository's glossary (if it keeps one) for
the vocabulary of the area, and the decision records
(`manifest:docs.decisions`) for what was decided there.

## Redact

This method has you show commands, outputs and captured artefacts. Redact every
secret first: write `<REDACTED>` in its place. Build loops against environment
variables, so the credential stays in the environment and not in what you show.
Captured artefacts carry authentication headers: quote only the lines that
carry the signal. If the redacted output is not enough to diagnose the bug, say
so and ask.

## Phase 1: Build a feedback loop

**This is the method.** Everything else is mechanical. With a tight pass/fail
signal for the bug (one that goes red on this bug) you will find the cause:
bisection, hypothesis testing and instrumentation all consume it. Without one,
no amount of staring at code helps. Spend disproportionate effort here.

Ways to construct one, roughly in this order:

1. A failing test at whatever seam reaches the bug: unit, integration, end to
   end.
2. A scripted request against a running development server.
3. A command-line invocation with a fixture input, diffing its output against a
   known-good snapshot.
4. A headless-browser script that drives the interface and asserts on the page,
   console and network.
5. Replay of a captured trace: save a real request, payload or event log to
   disk and replay it through the code path in isolation.
6. A throwaway harness: a minimal subset of the system (one service, dependencies
   faked) that exercises the code path with a single call.
7. A property or fuzz loop, when the bug is "sometimes wrong output": run a
   thousand random inputs and look for the failure mode.
8. A bisection harness, when the bug appeared between two known states (commit,
   dataset, version): automate "boot at state X, check, repeat" so the version
   control system's bisect can run it.
9. A differential loop: the same input through the old and the new version, or
   two configurations, and diff the outputs.
10. A human-driven loop, as a last resort. If a person must click, give them an
    exact numbered checklist and the exact thing to paste back, so the loop is
    still structured and its output feeds back to you.

### Tighten the loop

Treat the loop as a product. Once you have a loop, tighten it:

- Faster: cache setup, skip unrelated initialisation, narrow the test scope.
- Sharper: assert on the specific symptom, not "did not crash".
- More deterministic: pin time, seed the random generator, isolate the file
  system, freeze the network.

A 30-second flaky loop is barely better than none; a 2-second deterministic one
is a debugging superpower.

### Non-deterministic bugs

The goal is not a clean reproduction but a higher reproduction rate. Loop the
trigger a hundred times, parallelise, add stress, narrow timing windows, inject
sleeps. A 50% flake is debuggable; 1% is not, so keep raising the rate.

### When you cannot build a loop

Stop and say so. List what you tried. Ask for (a) access to an environment that
reproduces it, (b) a redacted captured artefact (log dump, core dump, network
capture, recording with timestamps), or (c) permission to add temporary
instrumentation to production. Do not go on to hypothesise without a loop. When
nobody can answer, end with those three requests, each with the default you
recommend.

### Done when: a tight loop that goes red

Phase 1 is done when you can name one command (a script path, a test
invocation, a request) that you have already run at least once (show the
invocation and its redacted output) and that is:

- **Red-capable**: it drives the real bug code path and asserts the exact
  reported symptom, so it can go red on this bug and green once fixed. "Runs
  without erroring" does not count.
- **Deterministic**: the same verdict every run (for flaky bugs, a pinned, high
  reproduction rate).
- **Fast**: seconds, not minutes.
- **Runnable unattended**.

If you catch yourself reading code to build a theory before this command
exists, stop: jumping to a hypothesis is the failure this method prevents.

## Phase 2: Reproduce and minimise

Run the loop and watch it go red. Confirm that it produces the failure that was
reported and not a different one nearby (wrong bug, wrong fix), that it
reproduces across runs, and that you have captured the exact symptom (message,
wrong output, timing) so later phases can verify the fix addresses it.

Then shrink the reproduction to the smallest scenario that still goes red. Cut
inputs, callers, configuration, data and steps one at a time, re-running after
each cut, and keep only what is load-bearing. Done when removing any remaining
element makes the loop go green. A minimal reproduction shrinks the hypothesis
space and becomes the regression test in Phase 5.

## Phase 3: Hypothesise

Generate three to five ranked hypotheses before testing any of them; a single
one anchors on the first plausible idea. Each must be falsifiable: state the
prediction it makes.

> If <X> is the cause, then <changing Y> will make the bug disappear, and
> <changing Z> will make it worse.

A hypothesis with no prediction is a vibe: sharpen it or discard it.

Show the ranked list to the person before testing: they often hold domain
knowledge that re-ranks it at once. Do not block on it; if nobody is there,
proceed with your ranking.

## Phase 4: Instrument

Each probe maps to a specific prediction from Phase 3. Change one variable at a
time.

1. A debugger or interactive inspection, if the environment supports it: one
   breakpoint beats ten log lines.
2. Targeted logs at the boundaries that distinguish hypotheses. Never "log
   everything and search".
3. Tag every debug log with a unique prefix such as `[DEBUG-a4f2]`, so cleanup
   is one search.

For a performance regression, logs are usually wrong. Establish a baseline
measurement (a timing harness, a profiler, a query plan), then bisect. Measure
first, fix second.

## Phase 5: Fix and regression test

Write the regression test before the fix, but only if there is a **correct
seam** for it: one where the test exercises the real bug pattern as it occurs
at the call site. If the only seam is too shallow (a single-caller test when
the bug needs several callers), a test there gives false confidence. If no
correct seam exists, that is itself a finding: the architecture is preventing
the bug from being locked down. Record it.

When a correct seam exists:

1. Turn the minimised reproduction into a failing test at that seam.
2. Watch it fail. If you forced the red by mutating code or a fixture, diff
   against a pristine copy to prove the mutation landed before you trust it.
3. Apply the fix.
4. Watch it pass.
5. Re-run the Phase 1 loop against the original, un-minimised scenario.

## Phase 6: Clean up

Required before you say it is done:

- The original reproduction no longer reproduces (the Phase 1 loop, re-run).
- The regression test passes, or the absence of a seam is documented.
- All `[DEBUG-...]` instrumentation is removed (search for the prefix).
- Throwaway prototypes are deleted, or moved to a clearly marked place.
- The hypothesis that proved correct is stated in the commit or pull request
  message, so the next debugger learns.

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
