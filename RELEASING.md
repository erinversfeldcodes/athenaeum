# Releasing, and the gate a release rests on

A merge to main that ships (a `feat`, `fix` or `perf` commit since the last tag) is released by
[`release.yml`](.github/workflows/release.yml) once CI has passed on it. Because the skills and review
lenses here reach every repository that takes the next release, a change to them is first replayed
against the current release by Hephaestium's evaluation, and a change shown worse is not released.
This is the same gate Hephaestium's own releases pass; its design is
[ADR 0057](https://github.com/erinversfeldcodes/hephaestium/blob/main/docs/adr/0057-a-release-is-gated-by-a-frozen-corpus-replayed-in-pairs-with-its-uncertainty-stated.md),
[0074](https://github.com/erinversfeldcodes/hephaestium/blob/main/docs/adr/0074-a-release-generates-its-own-gate-report-from-the-latest-main-within-a-budget.md)
and, for this repository,
[0076](https://github.com/erinversfeldcodes/hephaestium/blob/main/docs/adr/0076-an-arm-can-be-a-whole-athenaeum-checkout-and-an-athenaeum-change-is-gated-by-the-same-replay.md).

## What the gate measures

The candidate is the pull request's checkout; the current release is the latest tag. Each is an arm of
`heph eval replay` (`athenaeum=DIR`): the run's skills, the lock that names them and the lens of each
review come from that checkout. Both arms are run by the same published `heph` release and its
executor, installed with `scripts/install-release.sh latest` (checked against the release's
`SHA256SUMS`), so what differs is Athenaeum and nothing else. The corpora are Hephaestium's frozen
`lenses-v2`, `synthetic` and `integrity-v2`, taken from Hephaestium at one pinned commit
([`.github/actions/gate-sources`](.github/actions/gate-sources/action.yml)) and never copied here, with
that commit's `evals/thresholds.toml`. A figure fails only when the whole of its 95% interval is beyond
its threshold: a candidate shown worse on delivery, lens precision or lens recall (and on the integrity
figures where the corpus is the one the thresholds name) is refused; a difference the interval cannot
tell from none passes, and the report says so.

## What is gated

A pull request is gated when all of these hold, and otherwise passes the `gate` job at no cost:

- it would release: its title (which a squash merge makes the commit's message) or one of its commits
  (which a rebase merge keeps) is a `feat`, a `fix`, a `perf` or a breaking change;
- it changes shipped content. That is the files under `skills/`, `packs/`, `baseline/`, `contracts/`,
  `manifest/` and `src/` that an agent or a reader takes, leaving out conformance cases (`cases/`), the
  readmes of those directories and `skills/NOT-PORTED.md`. Tests, scripts, workflows and documents are
  not shipped. `scripts/gate.sh shipped-digest COMMIT` prints the digest, which does not depend on
  history, so a squash or rebase merge has the digest of the pull request's head;
- no passing report is stored for that digest.

A pass is stored on the `gate-reports` branch of this repository as `reports/<digest>.json` and
`reports/<digest>.results.json`, and the release made from the merge reads it back
(`scripts/gate.sh stored-report`) and spends nothing. The release workflow's own `gate` job is the
backstop for a commit that reached main with no stored report. Only the latest main is released.

## What a person sets up once

Nothing here has been created or read by the workflows' author; each is a person's to make.

1. **An environment named `release-gate`** (Settings, Environments). It must not require reviewers and
   must not limit deployment branches to main: a pull request's job runs on `refs/pull/<n>/merge`.
   Leave "Deployment branches" at all branches, or add that pattern.
2. **A secret `HEPH_GATE_AGENT_TOKEN` in that environment**: a Claude Code OAuth token (the one
   `claude setup-token` prints) or another credential the Claude Code CLI reads as
   `CLAUDE_CODE_OAUTH_TOKEN`. Use an account of its own, with a monthly spend limit set at the provider
   before the first run (at least ten gates at the budget below). Only the `gate` jobs are in the
   environment, and only the replay step reads the secret; it passes it to the agent process alone
   (`--agent-env`). Rotate it by making a new token, replacing the secret, then revoking the old one,
   every 90 days or at once if it may have been exposed. A missing or revoked secret fails the gate and
   releases nothing.
3. **Optional repository variables** `HEPH_GATE_BUDGET_USD` (the whole gate, default 12) and
   `HEPH_GATE_RUN_BUDGET_USD` (one run, default 1.00). The corpora take what the earlier ones left. A
   gate that stopped on its budget, or had none left for a corpus, is incomplete and fails: it is never
   a pass, so a budget set too low releases nothing.
4. **The `ci` check required on main**, as it is for every pull request, so a red `gate` cannot merge.
5. **The Hephaestium release the gate installs knows the `athenaeum` arm.** Until it is released the
   gate fails before spending anything, saying so.

## Cost

A gate replays 122 runs (22 of `lenses-v2`, 26 of `synthetic`, 74 of `integrity-v2`, one repeat each,
both arms). Earlier replays of those corpora spent between $0.06 and $0.08 a run, so about $8 to $10 a
gate; the default budget of $12 is a ceiling and not a forecast, and has not been measured for this
gate. It is spent only by a pull request that would release, changes shipped content and has no stored
report, and again by the release only for a commit with none. A newer push to a pull request cancels
the gate still running for the old one, which wastes what it had spent. Size the provider's limit for
the busiest weeks.

## The dry run

Before relying on it, a person:

1. creates the environment, the secret and the provider limit above;
2. sets `HEPH_GATE_BUDGET_USD` to `0.30` and `HEPH_GATE_RUN_BUDGET_USD` to `0.10`;
3. opens a small pull request titled `fix: ...` that changes a line of a skill or a lens;
4. expects `gate` to install heph and the Claude Code CLI, start the first replay, stop on its budget
   and fail as incomplete, so the pull request cannot merge, with `gate-evidence` attached to the run
   and nothing stored. That proves the secret, the installer, the CLI, the artifacts and the summary
   for under a dollar;
5. removes the two variables (or sets them back) and pushes the change again. That gate is the real one,
   and its pass is the first report: the report's figures and intervals are in `gate-evidence`
   (`gate-report.json`, `report.txt` for each corpus) and in the job summary. The release workflow
   can be run by hand on main (Actions, release, Run workflow) with `budget_usd` `0.30` and
   `run_budget_usd` `0.10` for the same dry run of its backstop; a suite that stops on its budget is a
   failed gate, so nothing is tagged.

## When the gate fails

Nothing merges, or nothing is tagged. Open the job summary: the gate's lines say which figure failed on
which corpus and why, and `gate-evidence` holds `<corpus>.report.txt` (the figures with their
intervals), `<corpus>.results.json` and `gate-report.json`.

- A candidate shown worse is a finding about the change: a lens that blocks more of the clean changes,
  catches fewer of the planted defects, or a skill that makes agents deliver less. Fix the change. Do not
  weaken a rule to make the gate pass.
- Too few entries or no data for a figure means the corpus cannot say, and fails: read the results.
- An incomplete suite means the budget was too low or the agent could not run (a missing or revoked
  credential, a provider limit reached): read the results before raising the variable.
- A failure of the workflow itself (the install, the CLI, a heph release that does not know the
  `athenaeum` arm) is fixed and the job re-run from Actions; a re-run spends again.
- A change to a pack the corpora ask a lens of (`python`, `integrity`, `elm`, `database`, `platform`,
  `privacy`) that removes or renames it is refused before anything runs, naming the lens.

## The override

A person who must release without the gate commits `.github/gate-overrides/<tag>.toml`, the tag being
the one the failed run was going to make:

```toml
person = "a-github-login"
reason = "at least ten characters saying why"
date = "2026-12-11"
```

An override with no person, no reason or no date, or any other key, is refused, and so is one naming
someone other than the person who committed it (the login is read from GitHub for the commit that last
changed the file). The release notes record who overrode and why.

## Moving the pinned Hephaestium commit

The pin is the one `ref` in [`.github/actions/gate-sources/action.yml`](.github/actions/gate-sources/action.yml).
Move it by a pull request when Hephaestium changes the corpora or the thresholds (a frozen corpus is
never changed, it is copied under a new name, and the gate's corpora are named in
[`.github/actions/gate-replay/action.yml`](.github/actions/gate-replay/action.yml)). A report made under
other thresholds or another frozen corpus than the pinned ones is refused, so a stale report is
refused rather than reused, and a pull request after the move is gated again.

## How this differs from Hephaestium's gate

The corpora, thresholds, installer and store script are Hephaestium's, taken at the pinned commit.
`scripts/gate.sh` is this repository's own, adapted from Hephaestium's `scripts/release.sh` and
`scripts/pr-gate.sh`, because the shipped content here is a different set of paths, the overrides live in
`.github/gate-overrides/`, the thresholds and frozen files are in another repository, and one report
holds three corpora. `scripts/test-gate.sh` plants a missing report, a stale digest, a failed report, a
suite with no budget and an override by someone else, and shows each refused;
`scripts/check-gate-workflow.sh` reads the workflows and refuses a replay with no budget, a credential
outside the replay step, an action not pinned by its commit, a gate that does not block the merge and a
release that does not check the report, and `scripts/test-check-gate-workflow.sh` plants each.
