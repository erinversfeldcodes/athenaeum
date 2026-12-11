#!/usr/bin/env bash
# The gate's decisions, in a scratch repository: what is shipped, whether a pull request is gated,
# and whether a release may rest on a report. Each case plants one fault (a missing report, a stale
# digest, a failed report, a suite with no budget, an override by someone else) and says what is
# refused. Nothing here runs a replay or reads a secret.
set -euo pipefail

root=$(git rev-parse --show-toplevel)
gate=$root/scripts/gate.sh
release=$root/scripts/release.sh
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
passed=0

fail() { echo "FAIL: $1" >&2; exit 1; }
ok() { passed=$((passed + 1)); }

# ---- a scratch repository with shipped and unshipped files ----
repo=$scratch/repo
mkdir -p "$repo"
cd "$repo"
git init -q -b main
git config user.name tester
git config user.email 1+tester@users.noreply.github.com
mkdir -p skills/scope packs/python src docs tests manifest/cases baseline/templates .github/workflows scripts
echo "# Scope" >skills/scope/SKILL.md
echo "skills readme" >skills/README.md
echo "not ported" >skills/NOT-PORTED.md
echo "a lens" >packs/python/review.md
echo "pub fn a() {}" >src/lib.rs
echo "case" >manifest/cases/a.toml
echo "{}" >manifest/schema.json
echo "readme" >baseline/templates/README.md
echo "top" >README.md
echo "docs" >docs/a.md
echo "test" >tests/a.rs
echo "workflow" >.github/workflows/ci.yml
echo "script" >scripts/a.sh
git add -A && git commit -qm "feat: the first"
first=$(git rev-parse HEAD)

digest_of() { "$gate" shipped-digest "$1"; }
change() { # path text message
  mkdir -p "$(dirname "$1")"
  echo "$2" >>"$1"
  git add -A && git commit -qm "$3"
}

# ---- what is shipped ----
d0=$(digest_of "$first")
[[ $d0 =~ ^[0-9a-f]{64}$ ]] || fail "the digest is not a sha256: $d0"
for path in README.md docs/a.md tests/a.rs .github/workflows/ci.yml scripts/a.sh skills/README.md skills/NOT-PORTED.md manifest/cases/a.toml; do
  change "$path" "more" "docs: touch $path"
  [[ $(digest_of HEAD) == "$d0" ]] || fail "a change to $path changed the shipped digest"
done
ok
for path in skills/scope/SKILL.md packs/python/review.md src/lib.rs manifest/schema.json baseline/templates/README.md skills/new/SKILL.md; do
  before=$(digest_of HEAD)
  change "$path" "more" "feat: touch $path"
  [[ $(digest_of HEAD) != "$before" ]] || fail "a change to $path did not change the shipped digest"
done
ok
# History does not matter: the same shipped content made by another commit has the same digest.
head_digest=$(digest_of HEAD)
git checkout -q --orphan squashed
git add -A && git commit -qm "feat: everything at once"
[[ $(digest_of HEAD) == "$head_digest" ]] || fail "a squash of the same content changed the digest"
git checkout -q main
git branch -q -D squashed
ok
"$gate" shipped-digest 0000000000000000000000000000000000000000 2>/dev/null && fail "a commit that does not exist had a digest"
ok

# ---- which titles release ----
for message in "feat: a" "fix: a" "perf: a" "feat(skills): a" "fix!: a" "chore!: a"; do
  "$release" would-release "$message" || fail "'$message' should release"
done
for message in "docs: a" "ci: a" "test: a" "chore: a" "refactor: a" "build(deps): a" "a title that is not conventional"; do
  if "$release" would-release "$message"; then fail "'$message' should not release"; fi
done
"$release" would-release "docs: a" "fix: a" || fail "one commit that releases is enough"
"$release" would-release $'chore: a\n\nBREAKING CHANGE: b' || fail "a breaking footer releases"
ok

# ---- reports ----
evals=$scratch/evals
mkdir -p "$evals"
echo 'min_entries = 5' >"$evals/thresholds.toml"
corpora="lenses-v2 synthetic integrity-v2"
for corpus in $corpora; do
  mkdir -p "$evals/$corpus"
  echo "frozen $corpus" >"$evals/$corpus/frozen.toml"
done
export GATE_EVALS_DIR=$evals
thresholds=$(shasum -a 256 "$evals/thresholds.toml" | cut -d' ' -f1)
frozen() { shasum -a 256 "$evals/$1/frozen.toml" | cut -d' ' -f1; }

target=$(git rev-parse HEAD)
digest=$(digest_of "$target")

corpus_report() { # corpus -> a heph gate report of one corpus, as heph writes it
  jq -n --arg c "$1" --arg t "$thresholds" --arg f "$(frozen "$1")" '{
    schema_version: 0, passed: true, candidate_arm: "candidate", current_arm: "current",
    corpus: $c, corpus_sha256: ("c" + $c), frozen_sha256: $f, thresholds_sha256: $t,
    paired_entries: 10, repeats: 1,
    suite: {spent_usd: 1.5, budget_usd: 6, planned_runs: 20, completed_runs: 20, stopped_by_budget: false},
    arms: [
      {name: "candidate", athenaeum: "/work", athenaeum_sha256: "aaaa", model: "sonnet"},
      {name: "current", athenaeum: "/prev", athenaeum_sha256: "bbbb", model: "sonnet"}
    ],
    decisions: [], failures: []
  }'
}
for corpus in $corpora; do corpus_report "$corpus" >"$scratch/$corpus.json"; done

make_report() { # out [jq filter applied to the combined report]
  "$gate" combine --commit "$target" --digest "$digest" --previous v1.2.3 --budget 12 --hephaestium "$(printf 'f%.0s' {1..40})" \
    "$scratch"/lenses-v2.json "$scratch"/synthetic.json "$scratch"/integrity-v2.json |
    jq "${2:-.}" >"$1"
}
good=$scratch/good.json
make_report "$good"
jq -e '.passed == true and (.corpora | length) == 3 and .suite.planned_runs == 60 and .suite.budget_usd == 12' "$good" >/dev/null ||
  fail "the combined report is not what the corpora say: $(cat "$good")"

accepts() { # name report
  "$gate" check --report "$2" v1.2.4 "$target" >/dev/null 2>"$scratch/err" || fail "$1: a good report was refused: $(cat "$scratch/err")"
}
refuses() { # name report reason-fragment
  if "$gate" check --report "$2" v1.2.4 "$target" >/dev/null 2>"$scratch/err"; then
    fail "$1: was accepted and should be refused"
  fi
  grep -q -- "$3" "$scratch/err" || fail "$1: refused for another reason than '$3': $(cat "$scratch/err")"
}

accepts "a good report" "$good"
notes=$("$gate" notes --report "$good" v1.2.4 "$target")
grep -q "The gate passed for commit $target" <<<"$notes" || fail "the notes do not say the gate passed: $notes"
ok

# a missing report
refuses "a missing report" "$scratch/nothing.json" "no gate report"

# a failed report, and one corpus that failed
make_report "$scratch/r.json" '.passed = false'
refuses "a failed report" "$scratch/r.json" "did not pass"
make_report "$scratch/r.json" '.corpora[1].passed = false'
refuses "a corpus that failed" "$scratch/r.json" "a corpus did not pass"
# a report from the combine step of a failed corpus is not a pass
jq '.passed = false' "$scratch/synthetic.json" >"$scratch/synthetic-failed.json"
"$gate" combine --commit "$target" --digest "$digest" --previous v1.2.3 --budget 12 --hephaestium "$(printf 'f%.0s' {1..40})" \
  "$scratch/lenses-v2.json" "$scratch/synthetic-failed.json" "$scratch/integrity-v2.json" | jq -e '.passed == false' >/dev/null ||
  fail "a corpus that failed did not fail the combined report"
ok

# a stale commit: the shipped content changed after the report
make_report "$scratch/stale.json"
change skills/scope/SKILL.md "a later change" "fix: a later change"
if "$gate" check --report "$scratch/stale.json" v1.2.4 "$(git rev-parse HEAD)" >/dev/null 2>"$scratch/err"; then
  fail "a stale report was accepted"
fi
if ! grep -q "changed since: skills/scope/SKILL.md" "$scratch/err"; then
  fail "a stale report did not name what changed: $(cat "$scratch/err")"
fi
ok
git reset -q --hard "$target"
# but a change to nothing shipped does not make it stale
change docs/a.md "after" "docs: after the report"
"$gate" check --report "$scratch/stale.json" v1.2.4 "$(git rev-parse HEAD)" >/dev/null 2>"$scratch/err" ||
  fail "a change to a document made a report stale: $(cat "$scratch/err")"
git reset -q --hard "$target"

# a suite with no budget, one that stopped on its budget, one that did not finish
make_report "$scratch/r.json" '.suite.budget_usd = 0'
refuses "no budget" "$scratch/r.json" "no budget"
make_report "$scratch/r.json" '.corpora[2].suite.budget_usd = 0'
refuses "a corpus with no budget" "$scratch/r.json" "no budget"
make_report "$scratch/r.json" '.corpora[0].suite.stopped_by_budget = true'
refuses "a suite stopped on its budget" "$scratch/r.json" "incomplete suite"
make_report "$scratch/r.json" '.corpora[0].suite.completed_runs = 19'
refuses "a suite that did not finish" "$scratch/r.json" "incomplete suite"
make_report "$scratch/r.json" '.corpora[0].suite.planned_runs = 0 | .corpora[0].suite.completed_runs = 0'
refuses "a suite that planned nothing" "$scratch/r.json" "incomplete suite"
ok

# the corpora and the thresholds the report was made under
make_report "$scratch/r.json" '.thresholds_sha256 = "0"'
refuses "other thresholds" "$scratch/r.json" "thresholds"
make_report "$scratch/r.json" '.corpora[1].frozen_sha256 = "0"'
refuses "another frozen corpus" "$scratch/r.json" "frozen"
make_report "$scratch/r.json" 'del(.corpora[2])'
refuses "a corpus missing" "$scratch/r.json" "integrity-v2"
make_report "$scratch/r.json" '.corpora += [.corpora[0]]'
refuses "a corpus twice" "$scratch/r.json" "single report"
make_report "$scratch/r.json" '.corpora[0].corpus = "other"'
refuses "a corpus that is not the gate's" "$scratch/r.json" "lenses-v2"
make_report "$scratch/r.json" '.corpora[0].arms[0].athenaeum_sha256 = null'
refuses "an arm that was not an Athenaeum checkout" "$scratch/r.json" "Athenaeum checkouts"
make_report "$scratch/r.json" '.shipped_digest = "nope"'
refuses "a digest that is not a sha256" "$scratch/r.json" "not a sha256"
ok

# ---- overrides: a person's own word ----
mkdir -p .github/gate-overrides
override() { # body
  printf '%s\n' "$1" >.github/gate-overrides/v1.2.4.toml
  git add -A && git commit -qm "chore: an override"
}
check_with_override() { "$gate" check --report "$scratch/nothing.json" v1.2.4 "$target"; }
override $'person = "tester"\nreason = "the gate cannot run today"\ndate = "2026-12-11"'
check_with_override >/dev/null 2>&1 || fail "an override by its author was refused"
override $'person = "someone-else"\nreason = "the gate cannot run today"\ndate = "2026-12-11"'
if check_with_override >/dev/null 2>"$scratch/err"; then fail "an override naming another person was accepted"; fi
grep -q "names someone-else, but it was committed by tester" "$scratch/err" || fail "wrong reason: $(cat "$scratch/err")"
override $'person = "tester"\nreason = "short"\ndate = "2026-12-11"'
if check_with_override >/dev/null 2>"$scratch/err"; then fail "an override with no reason was accepted"; fi
override $'person = "tester"\nreason = "the gate cannot run today"\ndate = "yesterday"'
if check_with_override >/dev/null 2>"$scratch/err"; then fail "an override with no date was accepted"; fi
override $'person = "tester"\nreason = "the gate cannot run today"\ndate = "2026-12-11"\nextra = "x"'
if check_with_override >/dev/null 2>"$scratch/err"; then fail "an override with another key was accepted"; fi
override $'person = "tester"\nreason = "the gate cannot run today"\ndate = "2026-12-11"'
if RELEASE_OVERRIDE_AUTHOR=other check_with_override >/dev/null 2>&1; then fail "the login GitHub gave was not what decided"; fi
RELEASE_OVERRIDE_AUTHOR=Tester check_with_override >/dev/null 2>&1 || fail "logins are not case sensitive"
notes=$("$gate" notes v1.2.4 "$target")
grep -q "Override of the gate" <<<"$notes" || fail "the notes do not say who overrode"
git reset -q --hard "$target"
ok

# ---- the stored report ----
store=$scratch/store
mkdir -p "$store/reports"
export GATE_STORE_DIR=$store
if "$gate" stored-report "$digest" >/dev/null 2>"$scratch/err"; then fail "a report nobody stored was found"; fi
cp "$good" "$store/reports/$digest.json"
echo '{"integrity-v2": {}}' >"$store/reports/$digest.results.json"
"$gate" stored-report "$digest" | jq -e '.passed == true' >/dev/null || fail "the stored report was not read"
"$gate" stored-report "$digest" --results | jq -e 'has("integrity-v2")' >/dev/null || fail "the stored results were not read"
jq '.passed = false' "$good" >"$store/reports/$digest.json"
if "$gate" stored-report "$digest" >/dev/null 2>&1; then fail "a stored report that failed was reused"; fi
jq '.shipped_digest = "'"$(printf 'e%.0s' {1..64})"'"' "$good" >"$store/reports/$digest.json"
if "$gate" stored-report "$digest" >/dev/null 2>&1; then fail "a stored report of other content was reused"; fi
jq '.thresholds_sha256 = "0"' "$good" >"$store/reports/$digest.json"
if "$gate" stored-report "$digest" >/dev/null 2>&1; then fail "a stored report under other thresholds was reused"; fi
cp "$good" "$store/reports/$digest.json"
ok

# ---- which pull requests are gated ----
base=$(git rev-parse HEAD)
decide() { # title -> prints "run=... digest=..." and the exit status in $status
  : >"$scratch/out"
  status=0
  EVENT_NAME=${EVENT_NAME:-pull_request} DRAFT=${DRAFT:-false} TITLE=$1 BASE=$base HEAD=$(git rev-parse HEAD) NO_SECRETS=${NO_SECRETS:-false} \
    GITHUB_OUTPUT=$scratch/out "$gate" decide 2>"$scratch/err" || status=$?
}
ran() { grep -q '^run=true$' "$scratch/out"; }

# a change to shipped content with a releasing title, nothing stored: it runs
git checkout -q -b pull "$base"
change skills/scope/SKILL.md "a new rule" "feat: a new rule"
decide "feat: a new rule"
ran || fail "a releasing pull request that changes a skill was not gated: $(cat "$scratch/err")"
grep -q "^digest=$(digest_of HEAD)$" "$scratch/out" || fail "the digest of the head was not given"
ok
# the same with a stored passing report: nothing is run
new_digest=$(digest_of HEAD)
sed "s/$digest/$new_digest/g" "$good" | jq --arg d "$new_digest" '.shipped_digest = $d' >"$store/reports/$new_digest.json"
decide "feat: a new rule"
ran && fail "a pull request with a stored report was gated again"
grep -q "stored passing gate report exists" "$scratch/err" || fail "the stored report was not named: $(cat "$scratch/err")"
rm "$store/reports/$new_digest.json"
ok
# a title and commits that do not release, over shipped content
git checkout -q -b typed "$base"
change skills/scope/SKILL.md "a reworded rule" "docs: reword a rule"
decide "docs: reword a rule"
ran && fail "a docs pull request was gated"
decide "ci: reword a rule"
ran && fail "a ci pull request was gated"
# a commit that releases is enough where the title does not, since a rebase merge keeps it
git checkout -q pull
decide "docs: the title says docs"
ran || fail "a pull request with a releasing commit was not gated"
git checkout -q pull
ok
# a draft, and an event that is not a pull request
git checkout -q pull
DRAFT=true decide "feat: a new rule"
ran && fail "a draft was gated"
EVENT_NAME=push decide "feat: a new rule"
ran && fail "a push was gated at the pull request"
ok
# a releasing title with nothing shipped changed
git checkout -q -b docs-only "$base"
change docs/b.md "a note" "docs: a note"
decide "feat: a note"
ran && fail "a pull request that changes nothing shipped was gated"
grep -q "changes no shipped content" "$scratch/err" || fail "the reason was not given: $(cat "$scratch/err")"
ok
# a fork's pull request that needs the gate and cannot have the credential fails and says so
git checkout -q pull
NO_SECRETS=true decide "feat: a new rule"
((status != 0)) || fail "a fork's pull request that needs the gate passed"
grep -q "needs a credential" "$scratch/err" || fail "a fork was not told why: $(cat "$scratch/err")"
git checkout -q typed
NO_SECRETS=true decide "docs: reword a rule"
((status == 0)) || fail "a fork's pull request that needs no gate failed"
ok

# ---- only the tip of main is released ----
"$gate" is-tip abc abc || fail "the tip was refused"
if "$gate" is-tip abc def 2>/dev/null; then fail "a commit that is not the tip was released"; fi
if "$gate" is-tip abc "" 2>/dev/null; then fail "an unreadable tip was taken as the tip"; fi
ok

echo "the gate's decisions hold ($passed groups of cases)"
