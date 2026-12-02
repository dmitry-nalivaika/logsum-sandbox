# Gap log

Things an agent exploring this repo fresh cannot safely infer from the code. Each entry was checked against the repo on 2026-12-02. Entries that need a human decision say so.

## 1. `ci-notes.md` says `main` has no CI, but it does

- **Claim:** `ci-notes.md:65` says "`main` has no workflow yet. CI will only run there after PR #1 is merged."
- **Reality:** PR #1 was merged (`633f24c`), and `.github/workflows/ci.yml` is tracked on `main` (added in `7f6ad1e`).
- **Why it's a gap:** The note was true when written, on the `add-tests` branch, and nothing updated it after the merge. An agent trusting it would conclude `main` is unprotected.
- **Resolve:** Update or delete the caveat in `ci-notes.md`. Needs owner approval, since it is a doc edit outside `src/` and `tests/`.

## 2. Zero-byte input file: rule exists, decision doesn't

- **Current behavior:** a zero-byte file exits 1 with `file is empty: no header row`. It's recorded only as an implementation note in `spec.md`, and `TestZeroByteFile` pins it.
- **Why it's a gap:** `test-notes.md` ("Decision: zero-byte file is a spec ambiguity") says the spec owner should decide and then move the rule into "Edge Cases". No owner or date is recorded, and the move hasn't happened. Passing tests only show the code matches its own note, not that the behavior is right.
- **Resolve:** Spec owner decides (error exit 1 vs the "No events found." exit 0 path), then updates `spec.md` and the tests together. Until then, don't change this behavior.

## 3. `by-hand-vs-agent.md` cites evidence that exists only on an unpushed local branch

- **Claim:** `by-hand-vs-agent.md:3` compares the original run on `min-count-flag` against "the replay on `replay/logsum`", and `:13` cites `provenance-notes.md`.
- **Reality (checked 2026-12-02):** `replay/logsum` exists locally, 4 commits ahead of `main` (`1cdd3f4`, `56b66a6`, `0272237`, `a98ed20`). It is not on `origin`, and `provenance-notes.md` exists only on that branch. `main` has neither. `provenance-notes.md` itself says "Nothing was pushed."
- **Why it's a gap:** On `main`, or in a fresh clone, the replay and its provenance note look like they never existed. The comparison's numbers (100 original vs 106 replay tests) can't be checked from `main`. The only copy is in one local repo, so losing that checkout loses the evidence.
- **Not verified:** the 100/106 test counts. `def test_` counts are 89 on `min-count-flag` and 81 on `replay/logsum`, which is consistent with parametrized tests expanding at runtime, but I haven't run either suite.
- **Resolve:** Owner decides whether to push `replay/logsum` or merge the provenance note into `main`. Don't delete the branch until then.

## Resolved, not a gap

- Parent `500-wide/` copies of `spec.md`, `logsum.py`, `test_logsum.py`, `CLAUDE.md` and the notes were diffed on 2026-12-02. They are a pre-`--min-count` snapshot and the sandbox is a strict superset (the parent has no `filter_counts`, no criterion 10, no `TestMinCount*`, no `TestInvalidUtf8`). Parent mtimes (Oct 7) are newer than the sandbox's (Oct 3) even though the content is older, so don't date them by mtime. Treat the sandbox as canonical. Whether the parent copies should be deleted is the owner's call.

## Not logged, on purpose

- `reader: Any` typing loss and the eager-`Counter` contract: already documented in `refactor-notes.md` and `stack.md`, so they are not gaps.
- CI pins Python 3.11 while the local `.venv` runs 3.14. No rationale is recorded.
