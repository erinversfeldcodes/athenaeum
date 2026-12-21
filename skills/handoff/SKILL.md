---
name: handoff
description: Compact the current conversation into a handoff document for a fresh agent to pick up the work. Use when a session is ending, its context is full, or the work moves to another agent.
---

# handoff

Write a document summarising the conversation so a fresh agent can continue
the work. The conventions in [the skills README](../README.md) apply.

1. Save it outside the workspace, in the operating system's temporary
   directory, so it is not committed by accident. Say the path.
2. Start with the date and time you wrote it, and tell the next agent that
   every claim was true then and may have moved on: check any state (branches,
   pull requests, tickets) before acting on it.
3. Do not duplicate what other artefacts already hold (specs, plans, decision
   records, tickets, commits, diffs). Reference them by path or link.
4. Include a "suggested skills" section naming the skills in this repository
   the next agent should use.
5. Redact anything sensitive: keys, passwords, personal data.
6. If you were told what the next session is for, tailor the document to it.

Done when a reader with none of the conversation could say what was done, what
remains, and what to check first.

---

Adapted from mattpocock/skills (MIT, Copyright (c) 2026 Matt Pocock); see
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md).
