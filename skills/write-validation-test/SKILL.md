---
name: write-validation-test
description: Write a test that really validates a behaviour, at the cheapest layer that would fail if the behaviour broke, and, where a browser test is the wrong tool, against a running stack through realistic user behaviour. Use when a behaviour needs a validation path, when a test audit cell is missing, or when asked to write a test, an acceptance test or a live-stack test for something.
---

# write-validation-test

Every behaviour must be possible to validate. "A browser test is the wrong tool
here" is never a reason to skip validation. It is a reason to choose a
different real test. This skill chooses the layer and, for tests against a
running stack, keeps them honest.

The conventions in [the skills README](../README.md) apply.

## 1. Choose the layer

Choose the cheapest layer that would **fail if the behaviour broke**, and add a
higher one only for what the lower cannot show.

| The behaviour is | The layer |
|---|---|
| Pure logic, parsing, one decision | unit |
| A boundary, a function of a service, one request handler | integration |
| A whole story, the person's goal start to finish | acceptance |
| That journey against real infrastructure and real outside services | running stack |
| What a browser renders and does | browser |
| A guarantee about the shape or integrity of stored data | a data test |

Find where such tests live and how to run them through the component's
declared commands (`manifest:components.*.test`), and the running stack
through `manifest:stack.start` and `manifest:stack.ready`. Follow the
repository's testing standard where it has one, and its stack's pack for
idiom (`manifest:components.*.pack`).

## 2. Tests against a running stack must act like a user

Such a test is expensive and earns its cost only if it reaches its state the
way a person does.

- **Drive the public surface.** Call what a user calls. Do not reach into the
  database, call private functions, or flip configuration to force the state.
- **Reach the precondition naturally.** To test "an expired session sends you
  to sign in", get a session that really expired or was really revoked. If the
  state cannot be reached through the public surface, the behaviour may be
  untestable as specified: say so, do not fake it.
- **Assert what the person observes** (statuses, bodies, redirects, what is
  shown), plus the durable effect where it matters.
- **No stand-ins on a real run.** The point is the failures that doubles hide.
  Allow for real latency, such as a cold start: retry the way a person would.
- **Read stored state on its own connection**, as the running system sees it,
  not through the test harness's own isolated or rolled-back connection: the
  harness may point at a different store than the stack under test.
- **Be aware of shared state.** Limits, lockouts and quotas on a shared
  environment are real and last past the run. Order tests so a saturating one
  runs last, and use values unique to the run.

## 3. Make it non-vacuous

- It must fail if the feature is removed or inverted. For a new test, see it
  fail first for the right reason. For a backfill, break the implementation
  and watch it fail ([mutation-probe](../mutation-probe/SKILL.md)).
- Assert behaviour, not existence: not "it ran", not "it returned something".
- The abuse and failure cases are the most valuable: a forged credential, an
  expired token, a wrong password, a repeated request. Cover them, not only
  the happy path.

## Output

The test, at its layer, with a line saying why that layer, and the evidence it
is non-vacuous. If a behaviour cannot be validated at any layer, say so
plainly: it becomes a reasoned not-applicable in the
[test-audit](../test-audit/SKILL.md), or a flag that the design needs to
change. Never a silent gap.

Stack-specific traps in running such tests (a harness that points at the wrong
store, a driver's encoding quirks) belong in that stack's pack, not here.
