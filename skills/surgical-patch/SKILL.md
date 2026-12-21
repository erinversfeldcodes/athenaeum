---
name: surgical-patch
description: Fix a bug or a small behaviour change at the narrowest responsible layer, with regression proof and the surrounding behaviour preserved. Use when the fix must stay small and be proven.
---

# surgical-patch

The conventions in [the skills README](../README.md) apply.

Reproduce failure first when economical; otherwise capture strongest available evidence.

- Trace symptom to responsible mechanism.
- Change narrowest layer that owns incorrect behavior.
- Preserve unrelated behavior and the person's changes.
- Avoid cleanup, renaming, and abstraction outside fix.
- Add only regression proof relevant to task.

Run focused proof plus nearest affected gate. Stop when failure is fixed and regression proof passes.

---

Adapted from the `surgical-patch` skill of JuliusBrussee/caveman, tag v5.1.0
(Apache-2.0, Copyright 2026 Julius Brussee), with changes: runtime commands,
session hooks and mode tracking removed. See
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md). "Caveman" is a trademark
of Julius Brussee; this skill is not an official Caveman product.
