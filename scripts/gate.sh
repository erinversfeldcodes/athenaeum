#!/usr/bin/env bash
# The evaluation gate of an Athenaeum change: what is shipped, whether a pull request needs the paid
# replay, the report the replay leaves, and whether a release may rest on it. Hephaestium's gate
# (its scripts/release.sh and scripts/pr-gate.sh) is the model, and RELEASING.md says how the two
# differ; this file is Athenaeum's own, adapted, because what is shipped, where the overrides are,
# where the thresholds and frozen corpora are (in Hephaestium, at a pinned commit) and that the
# report holds three corpora are all different here.
#
#   gate.sh shipped-digest COMMIT
#       the digest of the content a release ships at COMMIT: every file's mode, blob and path under
#       skills/, packs/, baseline/, contracts/, manifest/ and src/, leaving out conformance cases,
#       the readmes of those directories and skills/NOT-PORTED.md. History does not matter, so a
#       squash merge of a pull request has the digest of its head.
#   gate.sh decide
#       whether a pull request needs the paid replay; reads EVENT_NAME, DRAFT, TITLE, BASE, HEAD and
#       NO_SECRETS from the environment and writes run=, reason= and digest= to $GITHUB_OUTPUT
#   gate.sh stored-report DIGEST [--results]
#       the report (or, with --results, the replay's results) the gate stored for DIGEST on the
#       gate-reports branch, when it passed and fits the thresholds and corpora pinned now
#   gate.sh combine --commit SHA --digest D --previous TAG --budget USD --hephaestium SHA REPORT...
#       one report from the gate reports of the corpora, passed only if each passed
#   gate.sh check [--report FILE] TAG TARGET
#       fail unless the report is a pass for the content at TARGET, made under the pinned thresholds
#       and corpora by a suite that was bounded and ran in full, or a person recorded an override
#       for TAG
#   gate.sh notes [--report FILE] TAG TARGET
#       the release notes' section on the gate
#   gate.sh is-tip TARGET TIP
#       fail unless TARGET is the commit main points at now: only the latest main is released
#
# The thresholds and the frozen files are read from GATE_EVALS_DIR (default .gate/hephaestium/evals,
# where the workflows check Hephaestium out at the commit they pin), the corpora the report must
# hold are GATE_CORPORA, and the report to check is GATE_REPORT (default gate-report.json) or
# --report. GATE_STORE_DIR names a checkout of the gate-reports branch instead of reading it from
# GitHub, for tests.
set -euo pipefail

EVALS=${GATE_EVALS_DIR:-.gate/hephaestium/evals}
CORPORA=${GATE_CORPORA:-lenses-v2 synthetic integrity-v2}
REPORT=${GATE_REPORT:-gate-report.json}
OVERRIDES=.github/gate-overrides
# What a release ships, and what within it is not content an agent is given.
SHIPPED_RE='^(skills|packs|baseline|contracts|manifest|src)/'
UNSHIPPED_RE='/cases/|^(skills|packs|contracts|manifest)/([^/]+/)*README\.md$|^skills/NOT-PORTED\.md$'
LOGIN_RE='^[A-Za-z0-9]([A-Za-z0-9-]{0,37}[A-Za-z0-9])?$'
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi
}

shipped_files() { # COMMIT: the shipped paths with their mode and blob, as `git ls-tree` prints them
  git ls-tree -rz --full-tree "$1" | tr '\0' '\n' |
    S=$SHIPPED_RE X=$UNSHIPPED_RE awk -F'\t' '$2 ~ ENVIRON["S"] && $2 !~ ENVIRON["X"]'
}

shipped_digest() {
  local commit=${1:?usage: gate.sh shipped-digest COMMIT}
  if ! git cat-file -e "$commit^{commit}" 2>/dev/null; then
    echo "there is no commit $commit in this repository" >&2
    return 1
  fi
  shipped_files "$commit" |
    if command -v sha256sum >/dev/null 2>&1; then sha256sum | cut -d' ' -f1; else shasum -a 256 | cut -d' ' -f1; fi
}

# ---- overrides: a person's own word that they released without the gate ----

override_value() {
  sed -nE "s/^$2[[:space:]]*=[[:space:]]*\"([^\"\\\\]*)\"[[:space:]]*\$/\\1/p" "$1" | head -n1
}

check_override() {
  local file=$1 person reason date key trimmed
  while IFS= read -r line; do
    [[ -z ${line//[[:space:]]/} || $line == \#* ]] && continue
    key=${line%%[[:space:]=]*}
    case $key in
      person | reason | date) ;;
      *)
        echo "$file: unknown key '$key': an override has a person, a reason and a date, and nothing else" >&2
        return 1
        ;;
    esac
  done <"$file"
  person=$(override_value "$file" person)
  reason=$(override_value "$file" reason)
  date=$(override_value "$file" date)
  if ! [[ $person =~ $LOGIN_RE ]]; then
    echo "$file: person must be the GitHub login of the person who overrode the gate" >&2
    return 1
  fi
  trimmed=${reason//[[:space:]]/}
  if ((${#trimmed} < 10)); then
    echo "$file: reason must say why the gate was overridden, in at least ten characters" >&2
    return 1
  fi
  if ! [[ $date =~ ^[0-9]{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$ ]]; then
    echo "$file: date must be the day of the override, YYYY-MM-DD" >&2
    return 1
  fi
}

# The login of whoever committed an override: the one the workflow read from GitHub, passed in
# RELEASE_OVERRIDE_AUTHOR, else the one in a noreply address. Nothing for an address naming no login.
override_author() {
  local email
  if [[ -n ${RELEASE_OVERRIDE_AUTHOR:-} ]]; then
    echo "$RELEASE_OVERRIDE_AUTHOR"
    return 0
  fi
  email=$(git log -1 --format=%ae -- "$1")
  if [[ $email =~ ^([0-9]+\+)?([A-Za-z0-9-]+)@users\.noreply\.github\.com$ ]]; then
    echo "${BASH_REMATCH[2]}"
  fi
}

check_override_author() {
  local file=$1 person author
  person=$(override_value "$file" person)
  author=$(override_author "$file")
  if [[ -z $author ]]; then
    echo "$file: cannot tell who committed it, because its author's address is not a GitHub noreply address: commit it with yours, or let the release workflow pass the login in RELEASE_OVERRIDE_AUTHOR" >&2
    return 1
  fi
  if [[ $(tr '[:upper:]' '[:lower:]' <<<"$person") != "$(tr '[:upper:]' '[:lower:]' <<<"$author")" ]]; then
    echo "$file: names $person, but it was committed by $author: an override names the person who made it" >&2
    return 1
  fi
}

# ---- the report ----

# Whether the report says the gate passed, was made by suites that were bounded and ran in full, and
# holds exactly the corpora the gate is for.
report_standing() {
  local corpus
  if ! jq -e '.passed == true' "$REPORT" >/dev/null 2>&1; then
    echo "the gate report $REPORT says the gate did not pass" >&2
    return 1
  fi
  for corpus in $CORPORA; do
    if ! jq -e --arg c "$corpus" '[.corpora[]? | select(.corpus == $c)] | length == 1' "$REPORT" >/dev/null 2>&1; then
      echo "the gate report $REPORT holds no single report of the corpus $corpus: every corpus of the gate is replayed (GATE_CORPORA: $CORPORA)" >&2
      return 1
    fi
  done
  if ! jq -e --arg n "$(wc -w <<<"$CORPORA" | tr -d ' ')" '(.corpora | length) == ($n | tonumber)' "$REPORT" >/dev/null 2>&1; then
    echo "the gate report $REPORT holds corpora the gate is not for" >&2
    return 1
  fi
  if ! jq -e 'all(.corpora[]; .passed == true)' "$REPORT" >/dev/null 2>&1; then
    echo "the gate report $REPORT says a corpus did not pass" >&2
    return 1
  fi
  # A suite with no budget, or one that did not run all it planned, is not a measurement a release
  # rests on, whatever else the report says.
  if ! jq -e '(.suite.budget_usd // 0) > 0 and all(.corpora[]; (.suite.budget_usd // 0) > 0)' "$REPORT" >/dev/null 2>&1; then
    echo "the gate report $REPORT was made by a suite with no budget: a replay is always bounded, so run the evaluation again" >&2
    return 1
  fi
  if ! jq -e 'all(.corpora[]; (.suite.stopped_by_budget == false) and ((.suite.planned_runs // 0) > 0) and (.suite.completed_runs == .suite.planned_runs))' "$REPORT" >/dev/null 2>&1; then
    echo "the gate report $REPORT was made by an incomplete suite: run the evaluation again" >&2
    return 1
  fi
  # The two arms differ in the Athenaeum they were given and nothing else, and both were checkouts.
  if ! jq -e 'all(.corpora[]; (.arms | length == 2) and all(.arms[]; (.athenaeum_sha256 | type) == "string"))' "$REPORT" >/dev/null 2>&1; then
    echo "the gate report $REPORT does not say that both arms were Athenaeum checkouts: run the evaluation again" >&2
    return 1
  fi
}

# Whether the report was made under the thresholds and the frozen corpora pinned now.
report_basis() {
  local corpus found
  if [[ $(jq -r '.thresholds_sha256 // ""' "$REPORT") != "$(sha256_of "$EVALS/thresholds.toml")" ]]; then
    echo "the gate report was made under thresholds that are not those of $EVALS/thresholds.toml" >&2
    return 1
  fi
  for corpus in $CORPORA; do
    found=$(jq -r --arg c "$corpus" '.corpora[] | select(.corpus == $c) | .frozen_sha256 // ""' "$REPORT")
    if [[ $found != "$(sha256_of "$EVALS/$corpus/frozen.toml")" ]]; then
      echo "the gate report was made against a $corpus corpus that is not the frozen one in $EVALS/$corpus/frozen.toml" >&2
      return 1
    fi
  done
}

check_report() {
  local target=$1 tag=$2 candidate digest here
  if [[ ! -f $REPORT ]]; then
    echo "no gate report at $REPORT: the gate job makes one, or record an override in $OVERRIDES/$tag.toml (a GitHub login, a reason of at least ten characters and a date: see RELEASING.md)" >&2
    return 1
  fi
  report_standing || return 1
  candidate=$(jq -r '.candidate_commit // ""' "$REPORT")
  digest=$(jq -r '.shipped_digest // ""' "$REPORT")
  if ! [[ $digest =~ ^[0-9a-f]{64}$ ]]; then
    echo "the gate report's shipped_digest is not a sha256: run the evaluation again" >&2
    return 1
  fi
  here=$(shipped_digest "$target") || return 1
  if [[ $here != "$digest" ]]; then
    echo "the gate report measured shipped content $digest, and the content to release is $here: run the evaluation again" >&2
    if [[ $candidate =~ ^[0-9a-f]{40}$ ]] && git cat-file -e "$candidate^{commit}" 2>/dev/null; then
      git diff --name-only "$candidate" "$target" | S=$SHIPPED_RE X=$UNSHIPPED_RE awk '$0 ~ ENVIRON["S"] && $0 !~ ENVIRON["X"] { print "  changed since: " $0 }' >&2
    fi
    return 1
  fi
  report_basis
}

take_report_option() {
  ARGS=()
  if [[ ${1:-} == --report ]]; then
    if [[ -z ${2:-} ]]; then
      echo "--report needs the file of the gate report" >&2
      exit 2
    fi
    REPORT=$2
    shift 2
  fi
  ARGS=("$@")
}

gate_check() {
  take_report_option "$@"
  set -- "${ARGS[@]}"
  local tag=${1:?usage: gate.sh check [--report FILE] TAG TARGET} target=${2:?usage: gate.sh check [--report FILE] TAG TARGET}
  local file=$OVERRIDES/$tag.toml
  # An override that is there is held to its rules whether or not the gate passed, so that a
  # half-written one is not quietly ignored.
  if [[ -f $file ]]; then
    check_override "$file" || return 1
    check_override_author "$file" || return 1
    echo "the gate is overridden for $tag by $(override_value "$file" person)"
    return 0
  fi
  check_report "$target" "$tag" || return 1
  echo "the gate passed for $(jq -r .candidate_commit "$REPORT")"
}

gate_notes() {
  take_report_option "$@"
  set -- "${ARGS[@]}"
  local tag=${1:?usage: gate.sh notes [--report FILE] TAG TARGET} file
  file=$OVERRIDES/$tag.toml
  printf '## Evaluation gate\n\n'
  if [[ -f $file ]]; then
    printf -- '- Override of the gate, recorded in %s: by %s on %s: %s\n' "$file" \
      "$(override_value "$file" person)" "$(override_value "$file" date)" "$(override_value "$file" reason)"
  else
    jq -r '"- The gate passed for commit \(.candidate_commit) against \(.current_release) on the corpora \([.corpora[].corpus] | join(", ")): \(.paired_entries) paired entries; the suites spent $\(.suite.spent_usd) of a budget of $\(.suite.budget_usd). Hephaestium commit \(.hephaestium_commit) holds the corpora and thresholds."' "$REPORT"
  fi
  printf '\n'
}

is_tip() {
  local target=${1:?usage: gate.sh is-tip TARGET TIP} tip=${2:-}
  if [[ -z $tip ]]; then
    echo "the tip of main could not be read, so $target is not released" >&2
    return 1
  fi
  if [[ $target != "$tip" ]]; then
    echo "$target is not the tip of main, which is $tip: only the latest main is released, and the run for $tip makes the release" >&2
    return 1
  fi
}

# One report from the gate reports `heph eval gate --report-out` made, one for each corpus. The
# shipped digest and the commit are the caller's: heph computes them for the repository it runs in,
# which is not this one, and with Hephaestium's rule for what a release ships.
combine() {
  local commit='' digest='' previous='' budget='' pin=''
  while (($# > 0)); do
    case $1 in
      --commit | --digest | --previous | --budget | --hephaestium)
        [[ -n ${2:-} ]] || { echo "$1 needs a value" >&2; return 2; }
        case $1 in
          --commit) commit=$2 ;;
          --digest) digest=$2 ;;
          --previous) previous=$2 ;;
          --budget) budget=$2 ;;
          --hephaestium) pin=$2 ;;
        esac
        shift 2
        ;;
      *) break ;;
    esac
  done
  if [[ -z $commit || -z $digest || -z $previous || -z $budget || -z $pin ]] || (($# == 0)); then
    echo "usage: gate.sh combine --commit SHA --digest D --previous TAG --budget USD --hephaestium SHA REPORT..." >&2
    return 2
  fi
  jq -n --arg commit "$commit" --arg digest "$digest" --arg previous "$previous" \
    --argjson budget "$budget" --arg pin "$pin" --arg date "$(date -u +%Y-%m-%d)" '
    [inputs] as $r | {
      schema_version: 0,
      passed: (($r | length) > 0 and all($r[]; .passed == true)),
      date: $date,
      candidate_commit: $commit,
      shipped_digest: $digest,
      current_release: $previous,
      hephaestium_commit: $pin,
      thresholds_sha256: ($r[0].thresholds_sha256),
      paired_entries: ([$r[].paired_entries] | add),
      suite: {
        budget_usd: $budget,
        spent_usd: ([$r[].suite.spent_usd] | add),
        planned_runs: ([$r[].suite.planned_runs] | add),
        completed_runs: ([$r[].suite.completed_runs] | add),
        stopped_by_budget: (any($r[]; .suite.stopped_by_budget))
      },
      corpora: [$r[] | {corpus, passed, corpus_sha256, frozen_sha256, thresholds_sha256, paired_entries, repeats, suite, arms, decisions, failures}]
    }' "$@"
}

# The gate report stored for the shipped content DIGEST, printed when it is good for the thresholds
# and corpora pinned now.
stored_report() {
  local digest=${1:-} kind=${2:-} tmp status=0 name
  if ! [[ $digest =~ ^[0-9a-f]{64}$ ]]; then
    echo "usage: gate.sh stored-report DIGEST (a sha256, as shipped-digest prints it)" >&2
    return 2
  fi
  name=$digest.json
  [[ $kind == --results ]] && name=$digest.results.json
  tmp=$(mktemp)
  if [[ -n ${GATE_STORE_DIR:-} ]]; then
    cp "$GATE_STORE_DIR/reports/$name" "$tmp" 2>/dev/null || status=1
  else
    gh api -H "Accept: application/vnd.github.raw" \
      "repos/${GITHUB_REPOSITORY:?GITHUB_REPOSITORY names the repository}/contents/reports/$name?ref=gate-reports" >"$tmp" 2>/dev/null || status=1
  fi
  if ((status != 0)); then
    rm -f "$tmp"
    echo "no stored gate report for shipped content $digest" >&2
    return 1
  fi
  if [[ $kind == --results ]]; then
    cat "$tmp"
    rm -f "$tmp"
    return 0
  fi
  REPORT=$tmp
  if ! jq -e . "$REPORT" >/dev/null 2>&1; then
    rm -f "$tmp"
    echo "the stored file for $digest is not a gate report" >&2
    return 1
  fi
  if [[ $(jq -r '.shipped_digest // ""' "$REPORT") != "$digest" ]]; then
    rm -f "$tmp"
    echo "the stored report for $digest measured other shipped content than that: run the evaluation again" >&2
    return 1
  fi
  if ! { report_standing && report_basis; }; then
    rm -f "$tmp"
    return 1
  fi
  cat "$tmp"
  rm -f "$tmp"
}

# Whether a pull request needs the paid gate before it may merge. It does when it would release (its
# title, which a squash merge makes the commit's message, or one of its commits, which a rebase merge
# keeps, is a feat, a fix, a perf or a breaking change), changes what a release ships (the digest of
# the head differs from the base's), and has no passing report stored for the head's digest.
decide() {
  local out=${GITHUB_OUTPUT:-/dev/stdout} base head digest message
  local -a messages=()
  finish() { # run reason [digest]
    {
      echo "run=$1"
      echo "reason=$2"
      echo "digest=${3:-}"
    } >>"$out"
    echo "gate: $2" >&2
  }
  if [[ ${EVENT_NAME:?} != pull_request ]]; then
    finish false "this is not a pull request, so there is nothing to gate before a merge"
    return 0
  fi
  if [[ ${DRAFT:-false} == true ]]; then
    finish false "a draft pull request is not gated: it is when it is marked ready for review"
    return 0
  fi
  base=${BASE:?} head=${HEAD:?}
  while IFS= read -r -d '' message; do
    messages+=("$message")
  done < <(git log -z --no-merges --format=%B "$base..$head")
  if ! "$here/release.sh" would-release "${TITLE:-}" "${messages[@]+"${messages[@]}"}"; then
    finish false "nothing in this pull request would release (its title is read as the squash commit's message and each commit as a rebase merge's), so there is nothing to evaluate"
    return 0
  fi
  digest=$(shipped_digest "$head")
  if [[ $digest == "$(shipped_digest "$base")" ]]; then
    finish false "this pull request changes no shipped content (only tests, scripts, workflows and documents), so a release would not change"
    return 0
  fi
  if stored_report "$digest" >/dev/null 2>&1; then
    finish false "a stored passing gate report exists for shipped content $digest: nothing is run and nothing is spent" "$digest"
    return 0
  fi
  if [[ ${NO_SECRETS:-false} == true ]]; then
    echo "gate: this pull request would release and changes shipped content, so it needs the evaluation gate, and the gate needs a credential that a pull request from a fork or from Dependabot is not given. Push the change to a branch of this repository (a person with write access), or change the title to a type that does not release if the change is not meant to." >&2
    return 1
  fi
  finish true "this pull request would release and changes shipped content $digest, and no passing report is stored for it: the gate runs" "$digest"
}

case ${1:-} in
  shipped-digest) shipped_digest "${2:-}" ;;
  decide) decide ;;
  stored-report) stored_report "${2:-}" "${3:-}" ;;
  combine) combine "${@:2}" ;;
  check) gate_check "${@:2}" ;;
  notes) gate_notes "${@:2}" ;;
  is-tip) is_tip "${2:-}" "${3:-}" ;;
  *)
    echo "usage: gate.sh shipped-digest COMMIT|decide|stored-report DIGEST [--results]|combine ...|check [--report FILE] TAG TARGET|notes [--report FILE] TAG TARGET|is-tip TARGET TIP" >&2
    exit 2
    ;;
esac
