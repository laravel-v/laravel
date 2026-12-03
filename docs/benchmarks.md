# Benchmarks

Throughput comparison between Laravel V and a Laravel-inspired Rust port, measured on the same machine.

## Head-to-Head (Laravel V vs Rust)

Numbers live in [laravel-v/laravel-rust-bench](https://github.com/laravel-v/laravel-rust-bench): CI re-runs `GET /` (20,000 requests, concurrency 200) against the latest `main` on every push to either repo and publishes requests/sec, duration, and RAM there.

## In-Process Suite (v0.2.0)

`v run benchmarks/suite.v` measures framework internals without a network listener. Baseline on Windows 11, V 0.5.2:

| Benchmark | Ops/s |
| --------- | ----: |
| `router.dispatch` exact (20k dispatches) | ~35,336 |
| `container.make` (200k resolves) | ~3,921,569 |
| `validation` required/email/min/max (50k) | ~197,628 |
| `orm.exec_raw` insert `:memory:` (2k) | ~200,000 |

Re-run after touching the router, container, validation, or ORM and paste the new table here with before/after deltas.

## Reproducing

```sh
v run benchmarks/bench.v   # HTTP: needs servers on :8080 and :8000 (see bench repo)
v run benchmarks/suite.v   # in-process: no servers needed
```

Re-run the suite on each commit that touches the router, container, validation, or ORM, and update the table above with before/after deltas. HTTP numbers are published by bench CI, not here.

> [!NOTE]
> Numbers vary by host and toolchain. Treat them as a smoke signal for regressions, not absolute rankings.

Next: [Deployment](deployment.md)
