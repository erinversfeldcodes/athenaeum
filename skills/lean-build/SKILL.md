---
name: lean-build
description: Build feature work with a high risk of overbuilding: a complete narrow outcome with observable acceptance, explicit non-goals, reuse of the existing seam, and a stop condition. Use for new behaviour, product slices or integrations where scope discipline matters.
---

# lean-build

The conventions in [the skills README](../README.md) apply.

Turn feature into complete narrow outcome fitting system.

- Derive observable acceptance and explicit non-goals from request and repository.
- Trace entry point through layers owning invariants.
- Deliver coherent end-to-end path across responsible layers; never force work into one file, direct expression, or local patch.
- Reuse fitting seam. Refactor when patching duplicates behavior, weakens ownership, or hides root cause.
- Omit modes, providers, config, extensibility, and polish unless acceptance needs them.
- Add surface, dependency, service, config, or migration only for lifecycle design or acceptance; state material tradeoff.
- Keep work runnable.

Exercise path. Run focused proof. Stop when acceptance passes. Report only material omissions and trigger.

The stricter version of the same discipline for code is [ponytail](../ponytail/SKILL.md).

---

Adapted from the `lean-build` skill of JuliusBrussee/caveman, tag v5.1.0
(Apache-2.0, Copyright 2026 Julius Brussee), with changes: runtime commands,
session hooks and mode tracking removed. See
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md). "Caveman" is a trademark
of Julius Brussee; this skill is not an official Caveman product.
