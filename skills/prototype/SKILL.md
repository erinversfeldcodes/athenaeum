---
name: prototype
description: Build a throwaway prototype to answer one design question, either whether a state model or logic feels right, or what a user interface should look like. Use when someone wants to sanity-check a model before building it, or to see several options before choosing.
---

# prototype

A prototype is **throwaway code that answers a question**. The question decides
the shape. The conventions in [the skills README](../README.md) apply.

## Pick a branch

Identify which question is being answered, from the request, the surrounding
code, or by asking:

- "Does this logic or state model feel right?" Read [LOGIC.md](LOGIC.md).
- "What should this look like?" Read [UI.md](UI.md).

The two branches produce very different artefacts, so getting this wrong wastes
the whole prototype. If the question is ambiguous and nobody can answer,
default to whichever branch better matches the surrounding code (a backend
module is logic; a page or component is UI) and state the assumption at the top
of the prototype.

## Rules that apply to both

1. **Throwaway from day one, and clearly marked.** Put the prototype close to
   where it will be used (next to the module or page it prototypes) so context
   is obvious, and name it so a casual reader sees it is a prototype and not
   production. For a throwaway UI route, follow the routing convention the
   project already uses; do not invent a new top-level structure.
2. **Trivial to run.** A UI prototype starts from one command in the project's
   task runner. A logic demo is a single HTML file opened by double-click.
   Either way, no thinking is needed to start it.
3. **No persistence by default.** State lives in memory. Persistence is the
   thing the prototype may be checking, not something it depends on. If the
   question involves a database, use a scratch database or a local file with a
   clear "PROTOTYPE, wipe me" name.
4. **Skip the polish.** No tests, no error handling beyond what makes it
   runnable, no abstractions. The point is to learn something fast.
5. **Surface the state.** After every action (logic) or variant switch (UI),
   print or render the full relevant state so the reader sees what changed.
6. **Capture it when done.** Fold the validated decision into the real code.
   Then keep the prototype as a primary source: commit it to a throwaway branch,
   out of the main branch, and leave a pointer to that branch on the ticket
   that the work serves. Record the answer too (the verdict and the question it
   settled) in the ticket or a commit message. The main branch keeps only the
   validated decision.

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
