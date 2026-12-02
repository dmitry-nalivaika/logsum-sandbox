#!/usr/bin/env bash
# usage: test-deletion-guard.sh BASE HEAD
set -euo pipefail
base=$1; head=$2
deleted=$(git diff --diff-filter=D --name-only "$base...$head" -- 'tests/*.py' | grep -E '(^|/)(test_[^/]*|[^/]*_test)\.py$' || true)
[ -z "$deleted" ] && { echo "ok: no test files deleted"; exit 0; }
echo "deleted test files:"; echo "$deleted"
if git log --format=%B "$base..$head" | grep -Eq '^DELETE_TESTS:[[:space:]]*[^[:space:]]'; then
  echo "ok: DELETE_TESTS marker with reason found"; exit 0
fi
echo "FAIL: test file(s) deleted without 'DELETE_TESTS: <reason>' in a commit message" >&2
exit 1
