# Cold context

Cold context is what an agent exploring this repo fresh cannot infer from the code and should read only when it needs history or provenance. Start with [gap-log.md](gap-log.md): it lists the open gaps (a stale CI caveat in `ci-notes.md`, the undecided zero-byte-file rule, and replay evidence that exists only on the unpushed local `replay/logsum` branch), plus a note on why the parent `500-wide/` copies are not canonical. Rules for every session live in the hot file, `CLAUDE.md`; the stack and its architectural constraint live in the warm file, `../../docs/context/stack.md`.
