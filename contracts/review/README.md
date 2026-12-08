# Review verdict

What a review lens returns for one diff. A lens is a reviewer pointed at one
kind of concern (a stack, the contracts between components, whether the tests
would fail without the change), and the runtime chooses which lenses review a
change from the files it touches. Each returns one of these, so that a runtime
can read the result instead of a person reading a report.

- [`schema.json`](./schema.json) is the definition. Every field and rule is
  stated there and nowhere else.
- [`example.json`](./example.json) is an approval with a nit and a note.
- [`cases/`](./cases) holds verdicts that must be accepted and verdicts that must
  be rejected. See [how a contract is held to account](../README.md).

The method a lens follows to produce one is [the `review` skill](../../skills/review/SKILL.md).

## The three verdicts

| Verdict | Means | The findings must hold |
|---|---|---|
| `approved` | Nothing blocks the change. | No blocking finding. Advisory ones are fine. |
| `needs_revision` | It can be fixed in place. | At least one blocking finding. |
| `failed` | It cannot be revised into shape: the approach is wrong, a required item is missing, or there is a critical flaw. | At least one P0 finding. |

So a verdict cannot say it approved a change while listing something that
blocks it, or ask for a revision without saying what to revise.

## Findings

| Severity | Means | Blocks |
|---|---|---|
| `P0` | Must not merge in any form. | Always |
| `P1` | Must be fixed before merge. | Yes |
| `P2` | Should be fixed. | Only if the lens says so |
| `P3` | A nit. | No |

Every finding has `evidence`: the place it was seen, and what is there. The
place is written `path:line` or, for a span, `path:start-end`, for example
`src/fetch.rs:40` or `src/fetch.rs:40-44`. A file with no line is not enough,
because a reader cannot tell which line is meant and a tool that checks the
evidence against the change cannot either. Where the evidence is the output of a
command, give the command and the output, and still name the file and line the
output points to. A finding without evidence is an opinion and is rejected. A
blocking finding also has a `revision`, what to change, so whoever revises is
told rather than left to guess.

Evidence that names the place:

- `src/fetch.rs:40 drops the error from parse with let _ =.`
- `src/fetch.rs:40-44 builds the query from the request path.`

Evidence that does not, and so is not enough for a blocking finding:

- `src/fetch.rs drops an error.` (no line)
- `the fetch module discards errors.` (no file)

The schema holds `evidence` as free text, so this rule is stated here and in the
review skill, not enforced by the schema. `location` carries the same place as
data when the finding is about one place.

## The commit

A verdict names the commit it reviewed, forty lower-case hexadecimal digits. A
verdict about a diff that has since moved says nothing about the new one, so a
runtime must take a verdict for a commit only as a verdict for that commit.

## What it does not carry

The design registers of taste (the steward's) are a different vocabulary and are
not here. A lens that wants to say something that is not a finding puts it in
`notes`, which never blocks.
