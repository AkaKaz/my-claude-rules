---
name: commit
description: Prepare commits and PRs to Kazuma's git-hygiene standard — correct base branch, cleaned history, commits split by concern, and no faked CI. Invoke deliberately before committing or opening a PR.
disable-model-invocation: true
allowed-tools: Bash, Read
---

# Commit / PR hygiene

Follow these steps in order. If any check is ambiguous, **stop and ask** rather than guessing.

1. **Verify the base branch before anything.**
   - Work branches are cut from the agreed base (default: `develop`), one branch per purpose.
   - Never stack new work on a closed or already-merged branch, and never mix an unrelated purpose onto an existing branch.
   - Check the current branch and its merge state. If it is merged/closed, or its purpose does not match this change, STOP and confirm the correct base with the human before continuing.

2. **Clean the working history before it reaches the shared branch.**
   - Pre-review "wandering" commits (exploration, false starts, fixups) must not survive into history.
   - Use interactive rebase or `git reset --soft` to reshape into the intended commits.
   - Force-push is acceptable on your own feature branch (not on shared/protected branches).

3. **Split commits by concern, not by file or by time.**
   - One concern per commit. A typical split for a scaffold-then-build change is three commits:
     1. remove scaffolding / placeholder (雛形撤去)
     2. implementation (実装)
     3. docs
   - Do not combine concerns into a single commit "to save time."

4. **Do not fake green CI.**
   - If there are zero tests, do not reach for `--passWithNoTests` (or equivalents). Let the run show red.
   - Confirm the situation with the human; if the decision is to proceed, force-merge deliberately rather than masking the signal.
   - Note: the plugin's PreToolUse hook already blocks these flags; this step is the intent behind that guard.

5. **Write messages that name the concern.**
   - Subject line states the concern plainly. No emoji-encoded metadata in the subject.

## Failure handling
- Uncertain base branch or merge status → STOP and report; do not guess.
- History rewrite would touch a shared/protected branch → STOP and confirm before any force-push.
