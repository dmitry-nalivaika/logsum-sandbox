# CI gates

## Test-file deletion guard

**What it enforces.** A pull request must not delete a test file (`tests/**/test_*.py` or `*_test.py`) unless at least one commit message in the PR has a line `DELETE_TESTS: <reason>` with a non-empty reason. Without it, the `test-deletion-guard` check fails and prints the deleted paths.

**Why it exists for AI-assisted PRs.** An agent that is told "make the tests pass" can get there by removing the failing test instead of fixing the code, and a diff full of other changes can hide that. The suite stays green, so the existing `CI` check cannot see the problem. This gate does not judge whether a deletion is right. It makes every deletion a stated, reviewable decision with a reason in the history.

**What it does not catch.**
- Renaming a test file to a name pytest no longer collects, inside `tests/`. Checked on 2026-12-02: `tests/test_logsum.py` renamed to `tests/helper_logsum.py` exits 0 and the guard reports no deletion, because git sees a rename, not a delete. The tests silently stop running.
- Deleting individual test functions or assertions inside a file that stays. Only whole-file deletion is checked.
- Weakening a test (loosening an assertion, adding `skip` or `xfail`).
- Deleting files under `tests/fixtures/` or other non-`.py` test data. Checked: deleting `tests/fixtures/basic.csv` exits 0.
- A `DELETE_TESTS:` marker in the PR title or body. It must be in a commit message. The marker is also not tied to a particular file: one marker covers every deletion in the PR.

Moving a test file out of `tests/` is caught (checked: exit 1), because the new path falls outside the pattern, so git reports a deletion.

**Limitation to know first.** The rename gap above. If this matters, the fix is to detect renames away from a test-file name, not just deletions.

## What was set up, and where to find it

| Item | Where |
|---|---|
| Check logic | `scripts/test-deletion-guard.sh BASE HEAD` (exit 0 pass, 1 fail) |
| Workflow | `.github/workflows/test-deletion-guard.yml`, runs on `pull_request`; job name `test-deletion-guard` |
| Introduced in | PR #3 (`test-deletion-guard` into `main`) |
| Branch protection | `main` has `test-deletion-guard` as a required status check, set 2026-12-02 with `gh api -X PUT repos/dmitry-nalivaika/logsum-sandbox/branches/main/protection` |

Settings applied, so you can see them in GitHub under Settings, Branches, `main`: required status check `test-deletion-guard` (source: GitHub Actions); "require branches to be up to date" off; required pull request reviews not set; `enforce_admins` off, so repo admins can bypass the check; force pushes and branch deletion not allowed.

Read the current setting back with:

```
gh api repos/dmitry-nalivaika/logsum-sandbox/branches/main/protection/required_status_checks --jq '{contexts, strict}'
```

**Order matters.** The required check only reports once the workflow file exists on `main`. The protection was set before PR #3 was merged, so until PR #3 merges, a PR into `main` that does not carry the workflow waits on a check that never reports. Merge PR #3 first when setting this up again.

## How it was tested

| Case | Where | Result |
|---|---|---|
| Delete `tests/test_logsum.py`, no marker | local worktree | exit 1 |
| Same deletion plus a `DELETE_TESTS: replaced by new suite` commit | local worktree | exit 0 |
| No deletion | local worktree | exit 0 |
| PR #3 (no deletion) | GitHub Actions | `test-deletion-guard` passed |
| Throwaway PR #4 deleting the test file, no marker | GitHub Actions | `test-deletion-guard` failed; PR closed, branch deleted |

Not tested: a marker with an empty reason on the server (tested only in a scratch repo, exit 1), merge commits in the PR range, and PRs from forks.
