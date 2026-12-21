---
name: verify-and-stop
description: Prove that existing work meets its acceptance conditions without expanding scope: the smallest sufficient proof, the exact state of each check, then stop. Use for validation-only tasks, completion checks, focused gate runs and last-mile proof.
---

# verify-and-stop

The conventions in [the skills README](../README.md) apply.

Translate acceptance conditions into smallest sufficient proof set.

- Reuse still-current results with matching repository state.
- Run focused checks before wider gates.
- Distinguish pass, fail, unavailable, and blocked exactly.
- Do not edit product code unless verification request includes fixes.
- Do not add polish, cleanup, or unrelated tests after criteria pass.

Stop immediately when acceptance proof is complete. Report commands, results, and unresolved risk only.

---

Adapted from the `verify-and-stop` skill of JuliusBrussee/caveman, tag v5.1.0
(Apache-2.0, Copyright 2026 Julius Brussee), with changes: runtime commands,
session hooks and mode tracking removed. See
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md). "Caveman" is a trademark
of Julius Brussee; this skill is not an official Caveman product.
