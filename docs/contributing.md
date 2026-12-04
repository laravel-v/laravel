# Contributing

Thanks for helping with Laravel V. Small, tested, well-formatted PRs land fastest.

## Workflow

```sh
v fmt -w .
v -check main.v
v vet .
v test tests/
v run benchmarks/suite.v
v run tools/gen_docs.v
```

CI (`.github/workflows/ci.yml`) runs format check (`v fmt -l`), `v vet`, type check, the full test suite, in-process benchmarks, and the docs build on every push and PR.

1. Fork and branch from `main`.
2. Make a focused change.
3. Add or update tests for behavior changes.
4. Run the three commands above.
5. Open a PR describing behavior, not just diff.

## Standards

- `v fmt -w` on every V file you touch; confirm `v fmt -l` is clean.
- Keep changes consistent with the existing module layout (`models/`, `providers/`, `routes/`, `bootstrap/`).
- Prefer explicit container bindings over globals.
- Update docs (`docs/*.md`) alongside user-visible changes.
- Re-run `benchmarks/bench.v` if you touch hot paths and refresh [Benchmarks](benchmarks.md).

## Docs

Docs follow Laravel's style: concise prose, `##` sections, `v` code fences, tables for options, and `> [!NOTE]` / `> [!TIP]` / `> [!WARNING]` callouts. Cross-link related pages at the bottom with `Next:`.

Site preview:

```sh
v run tools/docs.v
# → site/*.html
```

Next: [Roadmap](roadmap.md) · [Testing](testing.md)
