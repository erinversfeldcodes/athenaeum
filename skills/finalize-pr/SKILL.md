---
name: finalize-pr
description: Close out a finished branch by writing its change-request description from real evidence, recording what it completed and what it leaves open, and tying the change to the tickets it settles so merging closes them. Use after the work is complete and a completion-audit has passed, or when asked to fill out, close out or finalise a change request. It packages finished work; it does not re-verify it.
---

# finalize-pr

The step that turns a verified branch into a change request a stranger can
review, with an honest trail of what it settled. It runs after the work is done,
ideally after [completion-audit](../completion-audit/SKILL.md) passed. It does
not re-verify the work, and it does not decide the work is done.

The conventions in [the skills README](../README.md) apply.

## Input

The branch name. Look up the open change request for it on the code host; do not
ask a person for its number. If there is none, stop and say so. If there is more
than one, list them and ask which.

## Before starting

- You can act on the code host as the account the repository expects. If you
  cannot, stop and say what is missing.
- The branch is checked out where you can read it.
- The work is complete. If you cannot tell, run
  [completion-audit](../completion-audit/SKILL.md) first. Do not finalise an
  epic with unmet done-when boxes or a stale test audit.

## Steps

1. **Find which tickets this branch finished.** A ticket is finished when every
   one of its done-when boxes is ticked with evidence. A ticket with an unticked
   box is not finished: leave it open and name it under follow-ups. List what
   will be settled and what will not, and confirm the list with a person before
   changing anything.
2. **Record the finished tickets where the repository keeps completed work.** If
   it keeps tickets as files, that is a move into its completed place; if the
   tracker holds them, a state change. Do the repository's own thing; never move
   open work.
3. **Match each finished ticket to its tracker identity, and never confuse two
   numbering schemes.** A key in a local file and an identifier on the code host
   are separate namespaces; one that matches by number is very likely an
   unrelated ticket, and closing it is the easiest mistake here. Create or look
   up the tracker item for each finished ticket, capture the identifier the
   tracker returns, and build an explicit map from the local key to it. The
   change request closes the tracker identifiers, never the local keys.
4. **Run a design review** of the cumulative change with
   [review](../review/SKILL.md). It is advisory and cannot block this skill.
   - A clean result or one with notes: carry its verdict and one line per
     finding into the description, and offer to file the serious findings as
     follow-ups.
   - Design concerns: put them to a person, who decides to fix now (stop, and
     return after) or to file and ship (file the follow-ups and record the
     override in the description). Record the choice.
5. **Write the description** from what happened:
   - what the change delivers, in substance rather than as a commit list;
   - how it was validated: the results of the gates that apply
     (`manifest:gates.*.run`), the stack journey where one ran
     (`manifest:stack`), and the completion verdict, with real numbers. A gate
     left to a pull-request check (`manifest:gates.*.ci_check`) is named as
     such. Anything skipped is said, with why;
   - the design review block;
   - follow-ups, tracked and not in this change: the tickets left open, and any
     findings filed;
   - what it closes, one line per tracker identifier from step 3.
   Write it to a file and apply it, so quoting cannot corrupt it.
6. **Commit the record changes, and do not push.** Pushing is for whoever owns
   the branch. Say that the branch has an unpushed commit and that it must be
   pushed for the change request to show the record moves. If the branch's
   history was rewritten, confirm the remote branch matches local before relying
   on what the change request shows.

## Report

The change request you filled; the review verdict and any follow-ups or
override; the map from local keys to tracker identifiers; what was recorded as
complete and what stayed open and why; and the unpushed commit.

## Rules

- **Never close by a local key.** Only by an identifier the tracker returned.
- **Do not invent validation.** Every number in the description comes from a run
  you can point to.
- **Do not record open work as finished.**
- **When nobody can answer** a question here, such as which of several change
  requests, or a design concern, end with the question and the default you would
  choose, and leave the description unapplied.
