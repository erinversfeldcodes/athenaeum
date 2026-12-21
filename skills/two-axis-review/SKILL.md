---
name: two-axis-review
description: Review the changes since a fixed point along two separate axes, Standards (does the code follow the repository's documented standards, plus a baseline of code smells as judgement calls) and Spec (does it match what the originating ticket asked), and report them side by side without merging them. Use when asked to review a branch, a pull request or work in progress against its spec, or to "review since X".
---

# two-axis-review

Review the changes since a fixed point along two axes:

- **Standards**: does the code follow the repository's documented standards?
- **Spec**: does the code faithfully implement the originating ticket or spec?

Run the axes apart so they do not pollute each other's context (separate
helpers with fresh contexts if the runtime has them, otherwise one after the
other, the second starting from the diff and not from the first's findings),
then aggregate. This skill is a method of its own; the lens-by-lens verdict in
the review contract is [review](../review/SKILL.md), and a reviewer there
works as one lens. The conventions in [the skills README](../README.md) apply.

## Steps

### 1. Pin the fixed point

The fixed point is what you were given (a commit, branch, tag, the default
branch). If none was given, ask; if nobody can answer, use the merge base with
the default branch (`manifest:default_branch`) and say so. The diff is the diff
against the merge base with that point, plus untracked files. List the commits
since it. Confirm the point resolves and the diff is not empty before going
further, so a bad reference fails here and not inside two reviews.

### 2. Find the spec

In this order: ticket references in the commit messages; a path you were given;
a spec under the repository's plans (`manifest:docs.plans`) matching the branch
or feature. If none is found, ask where it is. If there is none, the Spec axis
reports "no spec available" and says so in the summary.

### 3. Find the standards

Find every file that documents how code is written, including the
contributing guide and any coding-standards file, and the repository's testing
standard (`manifest:docs.testing`). On top of what the repository documents, the
Standards axis always carries the **smell baseline** below: a fixed set of code
smells from Fowler's *Refactoring*. Two rules bind it. The repository
overrides: a documented standard wins, and where it endorses something the
baseline would flag, suppress the smell. And every smell is a judgement call,
labelled as one ("possible Feature Envy"), never a hard violation. Skip
anything a tool already enforces.

- **Mysterious Name**: a name that does not reveal what the thing does or
  holds. Rename it; if no honest name comes, the design is murky.
- **Duplicated Code**: the same logic shape in more than one hunk or file.
  Extract it and call it from both.
- **Feature Envy**: a method reaching into another object's data more than its
  own. Move it onto the data it envies.
- **Data Clumps**: the same few fields or parameters travelling together.
  Bundle them into one type.
- **Primitive Obsession**: a primitive or string standing in for a domain
  concept. Give the concept its own small type.
- **Repeated Switches**: the same switch or condition cascade on one type
  recurring across the change. Replace with polymorphism or one shared map.
- **Shotgun Surgery**: one logical change forcing scattered edits across many
  files. Gather what changes together into one module.
- **Divergent Change**: one module edited for several unrelated reasons. Split
  it.
- **Speculative Generality**: abstraction, parameters or hooks for needs the
  spec does not have. Delete them.
- **Message Chains**: long navigation chains the caller should not depend on.
  Hide the walk behind one method.
- **Middle Man**: a unit that mostly delegates onward. Cut it; call the real
  target.
- **Refused Bequest**: a subtype that ignores or overrides most of what it
  inherits. Prefer composition.

### 4. Run both axes

**Standards**, given the diff, the commits, the standards files and the smell
baseline in full: report per file or hunk (a) every place the diff violates a
documented standard, citing the file and the rule, and (b) every baseline smell
you spot, naming it and quoting the hunk. Distinguish hard violations (a
documented standard breached) from judgement calls (always, for baseline
smells).

**Spec**, given the diff, the commits and the spec's text: report (a)
requirements asked for that are missing or partial, (b) behaviour in the diff
that was not asked for (scope creep), (c) requirements that look implemented
but look wrong. Quote the spec line for each finding.

### 5. Aggregate

Present the two reports under `Standards` and `Spec` headings, verbatim or
lightly cleaned. Do not merge or rerank findings across axes. End with one
line: the count of findings per axis and the worst issue within each axis.
Do not pick a single winner across axes; that is the reranking the separation
exists to prevent.

## Why two axes

A change can pass one axis and fail the other. Code that follows every standard
but implements the wrong thing: Standards pass, Spec fail. Code that does what
was asked but breaks conventions: Spec pass, Standards fail. Reporting them
separately stops one axis masking the other.

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
