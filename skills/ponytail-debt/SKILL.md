---
name: ponytail-debt
description: List every `shortcut:` comment as a debt ledger, so a deliberate deferral cannot quietly become permanent. One-shot report that changes nothing. Use when asked what was deferred or to list the shortcuts.
---

# ponytail-debt

Every deliberate shortcut taken under [ponytail](../ponytail/SKILL.md) is marked with a `shortcut:` comment naming
its ceiling and upgrade path. This collects them into one ledger so a deferral
can't quietly become permanent.

## Scan

Grep the repo for comment markers, skipping `.git` and everything the
`.gitignore` files ignore (dependencies, build output, caches, in any stack):

`git grep --no-index --exclude-standard -nE '(#|//|/[*]) ?shortcut:'`  (add other comment prefixes if your stack uses them)

If the person names their own marker word (for example TODO), search for that word instead.

Each hit is one ledger row. The comment prefix keeps prose that merely mentions
the convention out of the ledger. Skip hits that are not a deferral, like a note
about a keyboard shortcut.

## Output

One row per marker, grouped by file:

`<file>:<line>, <what was simplified>. ceiling: <the limit named>. upgrade: <the trigger to revisit>.`

The convention is `shortcut: <ceiling>, <upgrade path>`, so pull the ceiling
and the trigger straight from the comment. For an owner per row, add the blame of that line.

Flag the rot risk: any marker comment that names no upgrade path or
trigger gets a `no-trigger` tag, those are the ones that silently rot.

End with `<N> markers, <M> with no trigger.` Nothing found: `No shortcut debt. Clean ledger.`

## Boundaries

Reads and reports only, changes nothing. To persist it, write the ledger to a file the person names. One-shot.

---

Adapted from DietrichGebert/ponytail (MIT, Copyright (c) 2026 DietrichGebert);
see [THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
