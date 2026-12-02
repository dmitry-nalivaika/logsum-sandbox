# Stack reference

| Layer | Choice | Notes |
|---|---|---|
| Language | Python 3.11+ | CI pins 3.11. The local .venv runs 3.14. Don't use syntax newer than 3.11. |
| Framework | None | Source imports only the standard library (`csv`, `argparse`, `collections`, `sys`, `typing`); `pytest` is test-only. |
| Build tool | None | No pyproject.toml, no packaging. The script runs directly. |
| Test runner | pytest | Black-box tests: each test runs `python src/logsum.py <csv>` as a subprocess and checks argv, stdout, stderr and exit code. |
| Linter | ruff | Default config (no ruff.toml). CI runs `ruff check .`. |
| CI | GitHub Actions | `.github/workflows/ci.yml`: `pip install ruff pytest`, then lint, then test. |

## Commands
- Run: `python src/logsum.py data/sample_events.csv [--min-count N]`
- Lint: `ruff check .`
- Test: `python -m pytest -v` (use the venv: `.venv/bin/python -m pytest -v`)

## Architectural constraint
`count_events()` must return a fully materialised `Counter`, never a lazy
generator. `main()` relies on all reading, including any `UnicodeDecodeError`
from invalid UTF-8, finishing inside its `with open(...)` and `try` block,
so errors become a clean "error: ..." message and exit status 1 instead of a
traceback. `TestInvalidUtf8` enforces this. If you refactor toward streaming,
this breaks.

## Related constraints
- Single module (`src/logsum.py`). Don't split it up without updating the spec.
- Exit codes: 0 success, 1 input error, 2 usage error (from argparse).
- Warnings (skipped rows) go to stderr. The summary goes to stdout.
- Typing: the `reader: Any` parameters are a known, accepted loss of precision
  (see refactor-notes.md).
