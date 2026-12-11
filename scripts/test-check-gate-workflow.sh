#!/usr/bin/env bash
# The gate-workflow check, against the real workflows and against copies of them with one violation
# planted in each. This shows the check passes the workflows as they are and refuses each fault; it
# does not run the workflows, which need the gate's secret and are paid.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
check="$PWD/scripts/check-gate-workflow.sh"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

fail() { echo "FAIL: $1" >&2; exit 1; }

# plant <name>: write a copy of .github with the named fault into $scratch/<name>/.
plant() {
  mkdir -p "$scratch/$1"
  cp -R .github/workflows .github/actions "$scratch/$1/"
  python3 - "$scratch/$1" "$1" <<'PYTHON'
import sys

import yaml

root, fault = sys.argv[1:3]
paths = {
    "release": f"{root}/workflows/release.yml",
    "ci": f"{root}/workflows/ci.yml",
    "action": f"{root}/actions/gate-replay/action.yml",
    "sources": f"{root}/actions/gate-sources/action.yml",
}
docs = {name: yaml.safe_load(open(path)) for name, path in paths.items()}
release, ci, action, sources = docs["release"], docs["ci"], docs["action"], docs["sources"]
rgate, rtag = release["jobs"]["gate"], release["jobs"]["release"]
cgate = ci["jobs"]["gate"]
replay = next(s for s in action["runs"]["steps"] if "eval replay" in s.get("run", ""))


def drop(flag):
    replay["run"] = replay["run"].replace(flag + " ", "--ignored ", 1)


def upload(job):
    return next(s for s in job["steps"] if str(s.get("uses", "")).startswith("actions/upload-artifact"))


if fault == "no-budget":
    drop("--budget-usd")
elif fault == "no-run-budget":
    drop("--run-budget-usd")
elif fault == "no-agent-env":
    drop("--agent-env")
elif fault == "no-repeat":
    drop("--repeat")
elif fault == "an-arm-that-is-not-a-checkout":
    replay["run"] = replay["run"].replace(",athenaeum=$CURRENT_CHECKOUT", "", 1)
elif fault == "heph-is-built-here":
    action["runs"]["steps"].insert(0, {"name": "Build", "shell": "bash", "run": "cargo build --release -p heph"})
elif fault == "heph-is-not-the-latest-release":
    for s in action["runs"]["steps"]:
        s["run"] = s.get("run", "").replace("install-release.sh --print-env latest", "install-release.sh --print-env v0.1.0")
elif fault == "credential-in-another-action-step":
    other = next(s for s in action["runs"]["steps"] if str(s.get("name", "")).startswith("Report and gate"))
    other["env"] = {"TOKEN": "${{ inputs.agent-token }}"}
elif fault == "action-unpinned-action":
    action["runs"]["steps"].append({"uses": "actions/checkout@v4"})
elif fault == "sources-by-branch":
    sources["runs"]["steps"][0]["with"]["ref"] = "main"
elif fault == "sources-by-short-sha":
    sources["runs"]["steps"][0]["with"]["ref"] = "7cdaf75"
elif fault == "sources-unpinned-checkout":
    sources["runs"]["steps"][0]["uses"] = "actions/checkout@v7"
elif fault == "sources-another-repository":
    sources["runs"]["steps"][0]["with"]["repository"] = "someone/else"
elif fault == "sources-keeps-the-token":
    sources["runs"]["steps"][0]["with"]["persist-credentials"] = True
elif fault == "no-concurrency":
    del release["concurrency"]
elif fault == "cancels-running-release":
    release["concurrency"]["cancel-in-progress"] = True
elif fault == "unpinned-action":
    rgate["steps"][0]["uses"] = "actions/checkout@v7"
elif fault == "unpinned-by-short-sha":
    rgate["steps"][0]["uses"] = "actions/checkout@3d3c42e"
elif fault == "no-artifacts":
    rgate["steps"] = [s for s in rgate["steps"] if s is not upload(rgate)]
elif fault == "artifacts-only-on-success":
    del upload(rgate)["if"]
elif fault == "credential-for-the-job":
    rgate["env"]["TOKEN"] = "${{ secrets.HEPH_GATE_AGENT_TOKEN }}"
elif fault == "credential-in-another-step":
    next(s for s in rgate["steps"] if "is-tip" in s.get("run", ""))["env"] = {"T": "${{ secrets.HEPH_GATE_AGENT_TOKEN }}"}
elif fault == "credential-outside-the-environment":
    del rgate["environment"]
elif fault == "gate-not-the-shared-action":
    for s in rgate["steps"]:
        if s.get("uses") == "./.github/actions/gate-replay":
            s["uses"] = "./.github/actions/other"
elif fault == "gate-without-the-sources":
    rgate["steps"] = [s for s in rgate["steps"] if s.get("uses") != "./.github/actions/gate-sources"]
elif fault == "release-without-gate":
    rtag["needs"] = [n for n in rtag["needs"] if n != "gate"]
elif fault == "release-without-answer":
    rtag["needs"] = [n for n in rtag["needs"] if n != "answer"]
elif fault == "release-skips-the-report-check":
    for s in rtag["steps"]:
        s["run"] = s.get("run", "").replace("gate.sh check", "gate.sh notes")
elif fault == "release-checks-after-creating":
    steps = rtag["steps"]
    check = next(s for s in steps if "gate.sh check" in s.get("run", ""))
    steps.remove(check)
    steps.append(check)
elif fault == "release-skips-the-tip-check":
    for s in rtag["steps"]:
        s["run"] = s.get("run", "").replace("is-tip", "ignored")
elif fault == "answer-ignores-stored-reports":
    for s in release["jobs"]["answer"]["steps"]:
        s["run"] = s.get("run", "").replace("stored-report", "ignored")
elif fault == "gate-writes":
    rgate["permissions"] = {"contents": "write"}
elif fault == "answer-writes":
    release["jobs"]["answer"]["permissions"] = {"contents": "write"}
elif fault == "job-without-timeout":
    del release["jobs"]["answer"]["timeout-minutes"]
elif fault == "no-permissions":
    del release["permissions"]
elif fault == "pull-request-gate-does-not-block":
    ci["jobs"]["ci"]["needs"] = [n for n in ci["jobs"]["ci"]["needs"] if n != "gate"]
elif fault == "pull-request-gate-runs-first":
    cgate["needs"] = ["docs"]
elif fault == "pull-request-gate-does-not-cancel":
    cgate["concurrency"]["cancel-in-progress"] = False
elif fault == "pull-request-gate-without-concurrency":
    del cgate["concurrency"]
elif fault == "pull-request-gate-gates-drafts":
    for s in cgate["steps"]:
        if "env" in s and "DRAFT" in s["env"]:
            del s["env"]["DRAFT"]
elif fault == "pull-request-gate-stores-nothing":
    cgate["steps"] = [s for s in cgate["steps"] if "store-gate-report" not in s.get("run", "")]
elif fault == "pull-request-gate-does-not-decide":
    for s in cgate["steps"]:
        s["run"] = s.get("run", "").replace("gate.sh decide", "true")
elif fault == "pull-request-gate-cannot-store":
    cgate["permissions"] = {"contents": "read"}
elif fault == "pull-request-target":
    (ci.get("on") or ci.get(True))["pull_request_target"] = {"types": ["opened"]}
elif fault == "another-ci-job-writes":
    ci["jobs"]["docs"]["permissions"] = {"contents": "write"}
else:
    raise SystemExit(f"unknown fault {fault}")

for name, doc in docs.items():
    yaml.safe_dump(doc, open(paths[name], "w"), sort_keys=False, width=1000)
PYTHON
}

# The workflows as they are pass.
"$check" >/dev/null || fail "the check refuses the workflows as they are"

# Each fault is refused, for the reason that fault is about.
refused=0
refuse() { # fault fragment-of-the-reason
  refused=$((refused + 1))
  plant "$1"
  if "$check" "$scratch/$1" >"$scratch/$1.out" 2>"$scratch/$1.err"; then
    fail "$1: the check accepted it"
  fi
  grep -qi -- "$2" "$scratch/$1.err" || fail "$1: refused for another reason than '$2': $(cat "$scratch/$1.err")"
}

refuse no-budget "no --budget-usd"
refuse no-run-budget "no --run-budget-usd"
refuse no-agent-env "no --agent-env"
refuse no-repeat "repeated"
refuse an-arm-that-is-not-a-checkout "both Athenaeum checkouts"
refuse heph-is-built-here "builds heph"
refuse heph-is-not-the-latest-release "latest published heph release"
refuse credential-in-another-action-step "other than the replay"
refuse action-unpinned-action "not pinned"
refuse sources-by-branch "pin Hephaestium to a full commit SHA"
refuse sources-by-short-sha "pin Hephaestium to a full commit SHA"
refuse sources-unpinned-checkout "not pinned"
refuse sources-another-repository "does not take Hephaestium"
refuse sources-keeps-the-token "leaves the token"
refuse no-concurrency "no concurrency group"
refuse cancels-running-release "never cancelled"
refuse unpinned-action "not pinned"
refuse unpinned-by-short-sha "not pinned"
refuse no-artifacts "does not upload"
refuse artifacts-only-on-success "keeps nothing"
refuse credential-for-the-job "for the whole job"
refuse credential-in-another-step "other than the replay"
refuse credential-outside-the-environment "release-gate environment"
refuse gate-not-the-shared-action "the two gates cannot drift"
refuse gate-without-the-sources "gate-sources"
refuse release-without-gate "does not need the gate"
refuse release-without-answer "does not need the answer"
refuse release-skips-the-report-check "does not check the gate report"
refuse release-checks-after-creating "before the gate report is checked"
refuse release-skips-the-tip-check "tip of main"
refuse answer-ignores-stored-reports "stored"
refuse gate-writes "contents: read"
refuse answer-writes "write permissions"
refuse job-without-timeout "timeout-minutes"
refuse no-permissions "declares no permissions"
refuse pull-request-gate-does-not-block "not block\|does not need the gate"
refuse pull-request-gate-runs-first "cheaper"
refuse pull-request-gate-does-not-cancel "cancel in progress"
refuse pull-request-gate-without-concurrency "concurrency group per pull request"
refuse pull-request-gate-gates-drafts "draft"
refuse pull-request-gate-stores-nothing "store"
refuse pull-request-gate-does-not-decide "gate.sh"
refuse pull-request-gate-cannot-store "contents: write"
refuse pull-request-target "pull_request_target"
refuse another-ci-job-writes "write permissions"

echo "the gate-workflow check passes the workflows and refuses each of $refused planted faults"
