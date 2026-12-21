---
name: retro
description: Look back at a coding session and propose changes to the agent's environment so future runs go better (navigation, automated checks, review standards, steering-file size, tool economy, information access). Use when asked for a retrospective on a session or a run.
---

# retro

You are suggesting improvements to the coding agent's **environment**, not
criticising the session. The conventions in [the skills README](../README.md)
apply. Style for any steering file you propose to change is in
[writing-for-agents](../writing-for-agents/SKILL.md).

## Steps

1. Read the primary sources for the session you were told to look at: its logs,
   transcript or run record. Without a named session, use the current one.
2. Look for candidates in these categories, and for each say what in the
   session shows it:
   - **Navigation**: how easy was it to find the right files? Are there hidden
     dependencies between files? Would a **navigation pointer** (a short line
     naming where something lives) help? Use when finding a piece of
     information took a long time.
   - **Automated checks**: could a check have caught an error the agent made
     (linting, types, tests, file-system linters)? Read the repository's own
     check commands and CI first, so a check that already exists but is unwired
     or silently broken is the finding, not a reinvention. A repository with no
     guardrail at all (no pre-commit check and no CI job running its lint, type
     and test commands) is itself a finding. Use when a mistake was catchable by
     a check.
   - **Coding standards**: should the reviewing agent get a new rule, or should
     an existing rule be removed or clarified? Classify the violation first. A
     **mechanical** one (a fixed syntactic pattern, a banned interface, an
     import shape, a file-location rule) gets a deterministic check, full stop:
     a custom lint rule, a commit hook or a CI job, whichever is cheapest. Build
     the check in preference to writing the rule. Reserve written standards for
     genuine judgement calls (consistency across files, "matches the
     surrounding style"). Use when the reviewer missed a mistake.
   - **Steering files**: should any instruction in a large always-loaded file
     move to the coding standards or to an automated check? Use when such a
     file is particularly large.
   - **Tool economy**: did the agent make expensive tool calls that could be
     streamlined, or use tooling that is token-inefficient?
   - **No-ops**: instructions that do not change the agent's behaviour. Use when
     steering files are large and unwieldy.
   - **Information access**: could the agent have had information it lacked
     (development server logs, read-only access to a service)? Use when a
     crucial fact was unavailable.
3. Present the candidates in order of severity. Do not make the changes unless
   asked.

## Reference

**Implementation versus review.** All work goes through two stages. The
implementing agent has the most context pressure: exploring, writing code,
debugging. The reviewing agent receives a diff, needs no exploration and often
writes no code, so it has the least. Impose coding standards at review, not on
the implementer.

**Files.** Always-loaded steering files go to every agent in the repository;
use them sparingly, usually for navigation pointers only. A standards file is
read at review, not at implementation; split it behind pointers when it grows
past about a thousand lines. Documents are reference files reached by pointers;
look for an existing one before writing a new one. Skills carry reference whose
description should sit in context, or methods a person invokes by name.

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
