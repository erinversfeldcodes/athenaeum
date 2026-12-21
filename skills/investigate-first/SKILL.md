---
name: investigate-first
description: Diagnose an ambiguous failure before editing: separate symptom from cause, rank hypotheses by evidence, and report cause and proof without fixing. Use for unknown causes, intermittent behaviour, performance regressions, or investigations that need evidence-ranked hypotheses.
---

# investigate-first

The conventions in [the skills README](../README.md) apply.

Gather evidence before changing product code.

- Separate observed symptom from inferred cause.
- Trace inputs, state transitions, ownership boundaries, and failure output.
- Rank hypotheses by evidence and cheap falsification value.
- Do not edit until one credible mechanism explains evidence.
- Stop exploration when evidence is sufficient to name cause or exact blocker.

Report cause and proof. Make no fix unless task authorizes implementation.

---

Adapted from the `investigate-first` skill of JuliusBrussee/caveman, tag v5.1.0
(Apache-2.0, Copyright 2026 Julius Brussee), with changes: runtime commands,
session hooks and mode tracking removed. See
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md). "Caveman" is a trademark
of Julius Brussee; this skill is not an official Caveman product.
