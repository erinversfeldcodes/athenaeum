---
name: tdd
description: Test-driven development: the red then green loop and the reference that makes it produce tests worth keeping (what a good test is, seams, anti-patterns, when to mock). Use when building a feature or fixing a bug test-first, when asked for red-green-refactor, or when writing integration tests.
---

# tdd

TDD is the red then green loop. This skill is the reference that makes that
loop produce tests worth keeping: what a good test is, where tests go, the
anti-patterns, and the rules of the loop. Every section applies on every cycle:
consult them before and during the loop, not after. The conventions in
[the skills README](../README.md) apply.

When exploring the code, read the repository's glossary (if it keeps one) so
test names and interface vocabulary match the domain language, and respect the
decision records (`manifest:docs.decisions`) for the area. The repository's own
testing standard (`manifest:docs.testing`) wins over anything here where they
differ.

## What a good test is

A test verifies behaviour through a public interface, not implementation
detail. Code can change entirely; the test should not. A good test reads like a
specification: "a customer can check out with a valid cart" says exactly what
capability exists, and it survives refactors because it does not care about
internal structure.

See [tests.md](tests.md) for examples and [mocking.md](mocking.md) for when to
mock.

## Seams: where tests go

A **seam** is the public boundary you test at: the interface where you observe
behaviour without reaching inside. Tests live at seams, never against
internals.

**Test only at agreed seams.** Before writing any test, write down the seams
under test and confirm them with the person (or with the ticket, which may
already name them). No test is written at an unconfirmed seam. You cannot test
everything, so agreeing the seams first is how effort lands on the critical
paths and complex logic and not on every edge case. Ask: what is the public
interface, and which seams should we test? Give each proposed seam a one-line
note on what it catches and what it misses. When nobody can answer, choose the
highest seam that reaches the behaviour, state the choice, and go on.

When the shape of the interface is itself in question (how deep the module is,
where the seam belongs), use the vocabulary in
[codebase-design](../codebase-design/SKILL.md).

## Anti-patterns

- **Implementation-coupled**: mocks internal collaborators, tests private
  methods, or verifies through a side channel (querying the database instead of
  using the interface). The tell: the test breaks when you refactor and
  behaviour has not changed.
- **Tautological**: the assertion recomputes the expected value the way the
  code does, so it passes by construction and can never disagree with the code.
  Expected values come from an independent source of truth: a known literal, a
  worked example, the specification.
- **Mock drift**: a boundary mock returns, raises or writes something the real
  dependency never would, so the test passes against behaviour that does not
  exist. Take the mock's behaviour from an independent source too: a recorded
  response, the dependency's documentation or types, a contract test.
- **Horizontal slicing**: writing all tests first, then all implementation. Bulk
  tests verify imagined behaviour: you test the shape of things, the tests go
  insensitive to real change, and you commit to a test structure before
  understanding the implementation. Work in **vertical slices**: one test, one
  implementation, repeat, each test a **tracer bullet** that responds to what
  the last cycle taught you.

## Rules of the loop

- **Red before green.** Write the failing test first, then only enough code to
  pass it. Do not anticipate future tests or add speculative features.
- **One slice at a time.** One seam, one test, one minimal implementation per
  cycle.
- **Refactoring is not part of the loop.** It belongs to review (see
  [review](../review/SKILL.md)), not to the red then green cycle.

To check that the tests you wrote bite, see
[mutation-probe](../mutation-probe/SKILL.md).

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
