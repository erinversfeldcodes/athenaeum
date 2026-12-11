#!/usr/bin/env bash
# Whether the workflows that run the evaluation gate still have the shape that keeps it bounded and
# its credential contained. Nothing here runs a workflow; it reads the files and refuses ones that
#
#   - replay without a budget for the whole gate and one for each run, without naming the
#     environment variable the agent is given (--agent-env), or without both arms being Athenaeum
#     checkouts run by the published heph release (and not one built from a source here),
#   - hold the agent credential anywhere but the replay step (the composite action's, which the
#     jobs hand it to by name), or in a job that is not in the release-gate environment,
#   - leave the merge unblocked while the gate is red (the `ci` aggregate does not need the gate),
#     let a newer push leave a superseded gate running, or gate a draft,
#   - have no concurrency group that keeps one release waiting and never cancels a running one,
#   - use an action that is not pinned by its full commit SHA, or take Hephaestium at anything but
#     a full commit SHA,
#   - give a job no timeout, or more permissions than it needs,
#   - do not keep the gate's report and results as an artifact when the gate fails,
#   - let the job that tags run without the gate job, or without checking the report.
#
# usage: check-gate-workflow.sh [GITHUB_DIR]   (default .github: workflows/ and actions/)
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
exec python3 - "${1:-.github}" <<'PYTHON'
import re
import sys

import yaml

directory = sys.argv[1]
release = yaml.safe_load(open(f"{directory}/workflows/release.yml"))
ci = yaml.safe_load(open(f"{directory}/workflows/ci.yml"))
action = yaml.safe_load(open(f"{directory}/actions/gate-replay/action.yml"))
sources = yaml.safe_load(open(f"{directory}/actions/gate-sources/action.yml"))
failures = []
COMPOSITE = "./.github/actions/gate-replay"
SOURCES = "./.github/actions/gate-sources"
TOKEN = "HEPH_GATE_AGENT_TOKEN"
PINNED = re.compile(r"[^@\s]+@[0-9a-f]{40}")


def steps_of(job):
    return job.get("steps", [])


def text_of(step):
    return str(step.get("run", ""))


def dump(value):
    return yaml.dump(value)


# ---- the replay, in the composite action both gates use ----
replays = [s for s in action["runs"]["steps"] if "eval replay" in text_of(s)]
if len(replays) != 1:
    failures.append("the gate-replay action must have exactly one step that runs `heph eval replay`")
else:
    replay = text_of(replays[0])
    if not re.search(r"(^|\s)--budget-usd\s", replay):
        failures.append("the replay has no --budget-usd, so the gate is not bounded")
    if "--run-budget-usd" not in replay:
        failures.append("the replay has no --run-budget-usd, so a run is not bounded")
    if "--agent-env" not in replay:
        failures.append("the replay has no --agent-env, so the agent is not given its credential by name")
    if "--repeat" not in replay:
        failures.append("the replay does not say how many times each entry is repeated")
    if len(re.findall(r"--arm \"[a-z]+=[^\"]*athenaeum=", replay)) != 2:
        failures.append("the replay's two arms are not both Athenaeum checkouts (athenaeum=DIR)")
    # The credential reaches the replay step and no other step of the action.
    for step in action["runs"]["steps"]:
        if "inputs.agent-token" in dump(step) and step is not replays[0]:
            failures.append(f"the gate-replay action gives the credential to a step other than the replay: {step.get('name')}")
everything = "\n".join(text_of(s) for s in action["runs"]["steps"])
if not re.search(r"install-release\.sh\s+(--print-env\s+)?latest\b", everything):
    failures.append("the gate-replay action does not install the latest published heph release with scripts/install-release.sh")
if "cargo build" in everything or "cargo install" in everything:
    failures.append("the gate-replay action builds heph: the gate measures Athenaeum with the published release, not a build")
for step in action["runs"]["steps"]:
    used = step.get("uses")
    if used and not PINNED.fullmatch(used):
        failures.append(f"the gate-replay action uses `{used}`, which is not pinned by a full commit SHA")
for needed in ("gate-report.json", "results.json", "report.txt"):
    if needed not in everything:
        failures.append(f"the gate-replay action does not collect {needed} for the artifact")

# ---- where Hephaestium is taken from ----
checkouts = [s for s in sources["runs"]["steps"] if str(s.get("uses", "")).startswith("actions/checkout@")]
if len(checkouts) != 1:
    failures.append("the gate-sources action must check Hephaestium out once")
else:
    step = checkouts[0]
    if not PINNED.fullmatch(step["uses"]):
        failures.append(f"the gate-sources action uses `{step['uses']}`, which is not pinned by a full commit SHA")
    with_ = step.get("with", {})
    if with_.get("repository") != "erinversfeldcodes/hephaestium":
        failures.append("the gate-sources action does not take Hephaestium")
    if not re.fullmatch(r"[0-9a-f]{40}", str(with_.get("ref", ""))):
        failures.append("the gate-sources action does not pin Hephaestium to a full commit SHA: a branch or a tag moves, and the corpora and thresholds would move with it")
    if with_.get("persist-credentials") is not False:
        failures.append("the gate-sources action leaves the token in the checkout")


# ---- both gates: the same shape ----
def check_gate(where, workflow, job):
    uses = [s for s in steps_of(job) if s.get("uses") == COMPOSITE]
    if len(uses) != 1:
        failures.append(f"{where}: the gate job must use {COMPOSITE} once, so the two gates cannot drift")
    if not any(s.get("uses") == SOURCES for s in steps_of(job)):
        failures.append(f"{where}: the gate job does not take Hephaestium's corpora from {SOURCES}")
    if job.get("environment") != "release-gate":
        failures.append(f"{where}: the gate job is not in the release-gate environment that holds the credential")
    if "timeout-minutes" not in job:
        failures.append(f"{where}: the gate job has no timeout-minutes")
    # The credential is given to the composite step by name, and to nothing else in the workflow.
    for name, other in workflow["jobs"].items():
        for step in steps_of(other):
            if TOKEN in dump(step) and not (other is job and step.get("uses") == COMPOSITE):
                failures.append(f"{where}: job {name}: the credential reaches a step other than the replay: {step.get('name', step.get('uses'))}")
        if TOKEN in dump({k: v for k, v in other.items() if k != "steps"}):
            failures.append(f"{where}: job {name}: the credential is set for the whole job, not for the replay step")
    if TOKEN in dump({k: v for k, v in workflow.items() if k != "jobs"}):
        failures.append(f"{where}: the credential is set for the whole workflow")
    # The report and the results are kept as an artifact, also when the gate failed.
    ups = [s for s in steps_of(job) if str(s.get("uses", "")).startswith("actions/upload-artifact@")]
    if not ups:
        failures.append(f"{where}: the gate job does not upload the report and the results as an artifact")
    elif not any("always()" in str(s.get("if", "")) for s in ups):
        failures.append(f"{where}: the gate job's upload is not `if: always()`, so a failed gate keeps nothing")


# ---- every action pinned, every job timed, permissions declared, in both workflows ----
for where, workflow in (("release.yml", release), ("ci.yml", ci)):
    if "permissions" not in workflow:
        failures.append(f"{where}: the workflow declares no permissions")
    for name, job in workflow["jobs"].items():
        if "timeout-minutes" not in job:
            failures.append(f"{where}: job {name} has no timeout-minutes")
        for step in steps_of(job):
            used = step.get("uses")
            if used and used not in (COMPOSITE, SOURCES) and not used.startswith("./") and not PINNED.fullmatch(used):
                failures.append(f"{where}: job {name}: `{used}` is not pinned by a full commit SHA")

# ---- release.yml ----
gate = release["jobs"].get("gate")
tagging = release["jobs"].get("release")
if gate is None or tagging is None:
    print("release workflow: it has no `gate` job and `release` job", file=sys.stderr)
    sys.exit(1)
check_gate("release.yml", release, gate)
concurrency = release.get("concurrency")
if not isinstance(concurrency, dict) or not concurrency.get("group"):
    failures.append("release.yml: the workflow has no concurrency group, so two releases could run at once")
elif concurrency.get("cancel-in-progress") is not False:
    failures.append("release.yml: the concurrency group must set cancel-in-progress to false: a running release is never cancelled")
needs = tagging.get("needs", [])
needs = [needs] if isinstance(needs, str) else needs
if "gate" not in needs:
    failures.append("release.yml: the release job does not need the gate job")
if "answer" not in needs:
    failures.append("release.yml: the release job does not need the answer job")
publishing = "\n".join(text_of(s) for s in steps_of(tagging))
if "gate.sh check" not in publishing or "--report" not in publishing:
    failures.append("release.yml: the release job does not check the gate report with `gate.sh check --report`")
if "is-tip" not in publishing:
    failures.append("release.yml: the release job does not refuse a commit that is not the tip of main")
if "gh release create" in publishing:
    check_at = publishing.find("gate.sh check")
    create_at = publishing.find("gh release create")
    if check_at < 0 or check_at > create_at:
        failures.append("release.yml: the release is created before the gate report is checked")
if (tagging.get("permissions") or {}).get("contents") != "write":
    failures.append("release.yml: the release job needs contents: write, to create the release")
if (gate.get("permissions") or {}).get("contents") != "read":
    failures.append("release.yml: the gate job must declare contents: read")
for name, job in release["jobs"].items():
    if name != "release" and "write" in str((job.get("permissions") or {}).values()):
        failures.append(f"release.yml: job {name} has write permissions and only release needs them")
answering = "\n".join(text_of(s) for s in steps_of(release["jobs"]["answer"]))
if "stored-report" not in answering:
    failures.append("release.yml: the answer job does not look for the report the pull request's gate stored")

# ---- ci.yml: the gate is a condition of the merge ----
pr_gate = ci["jobs"].get("gate")
aggregate = ci["jobs"].get("ci")
triggers = ci.get("on") or ci.get(True) or {}
if "pull_request_target" in triggers:
    failures.append("ci.yml: the workflow runs on pull_request_target, which would give a pull request's code the secrets")
if pr_gate is None:
    failures.append("ci.yml: it has no `gate` job")
else:
    check_gate("ci.yml", ci, pr_gate)
    ci_needs = aggregate.get("needs", [])
    if "gate" not in ci_needs:
        failures.append("ci.yml: the `ci` aggregate does not need the gate job, so a merge is not blocked while the gate is red")
    cheap = set(pr_gate.get("needs", []))
    if not {"docs", "commits", "rust"} <= cheap:
        failures.append("ci.yml: the gate does not wait for the cheaper required jobs (docs, commits, rust)")
    group = pr_gate.get("concurrency")
    if not isinstance(group, dict) or "pull_request.number" not in str(group.get("group")):
        failures.append("ci.yml: the gate has no concurrency group per pull request")
    elif group.get("cancel-in-progress") is not True:
        failures.append("ci.yml: the gate's concurrency must cancel in progress, so a newer push cancels a superseded gate")
    if "draft" not in dump(pr_gate).lower():
        failures.append("ci.yml: the gate does not skip a draft pull request")
    if (pr_gate.get("permissions") or {}).get("contents") != "write":
        failures.append("ci.yml: the gate job needs contents: write, to store its report")
    for name, job in ci["jobs"].items():
        if name != "gate" and "write" in str((job.get("permissions") or {}).values()):
            failures.append(f"ci.yml: job {name} has write permissions and only gate needs them")
    store = [s for s in steps_of(pr_gate) if "store-gate-report" in text_of(s)]
    if not store:
        failures.append("ci.yml: the gate does not store its passing report")
    if "gate.sh decide" not in dump(pr_gate):
        failures.append("ci.yml: the gate does not decide with scripts/gate.sh whether it is needed, and whether a stored report answers it")

if failures:
    for failure in failures:
        print(f"gate workflow: {failure}", file=sys.stderr)
    sys.exit(1)
print("the gate workflows bound the replay, contain the credential, block the merge and keep their evidence")
PYTHON
