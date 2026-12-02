# Project context
A small CLI tool that reads `events.csv` (columns: timestamp, level, service, message)
and prints a counted summary grouped by service and log level.
Case: Meridian Phase 1 — services: checkout-service, cart-api, identity-service.

# Conventions
- All source code in `src/`.
- All tests in `tests/`.
- Use `pytest` for tests; `ruff` for linting.
- Type hints on all public functions.
- No production data, no real log files, no secrets.

# Utilities to prefer
- `csv` (stdlib) for parsing — not pandas.
- `argparse` (stdlib) for CLI — not click or typer.
- `collections.Counter` for aggregation.

# Escalation gates
- Do not write to files outside `src/` and `tests/` without asking.
- Do not install new packages without asking.
- Do not run shell commands that touch the network.

# Read first
- `spec.md` is the source of truth for behavior. Change it before changing code.
- `docs/context/stack.md` has the stack, commands and the architectural constraint.

# Workflow
1. Spec change first, then tests, then code. Never the reverse.
2. Keep diffs small and scoped to what was asked. No drive-by refactors.
3. Done means `ruff check .` and `pytest -v` both pass. Report the actual output.
4. If the spec is silent on a case, don't guess. Add it to "Implementation notes"
   in `spec.md` and tell me.

# Hard rules
- Test data lives in `tests/fixtures/`. Never edit a test just to make it pass;
  if a test and the spec disagree, stop and ask.
- `count_events()` must return a fully materialised `Counter`, not a generator
  (see `docs/context/stack.md`).
- Don't treat `tests/test_logsum.py` as independent proof: most of it derives
  from `spec.md` plus its implementation notes (see `test-notes.md`).
- Never overwrite or delete existing instruction files.