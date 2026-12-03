# Benchmarks

Throughput comparison between Laravel V and a Laravel-inspired Rust port, measured on the same machine.

## Setup

- Host: Windows 11, V 0.5.2, Rust release build, localhost
- Endpoint: `GET /` returning `Home`
- Load: 20,000 requests, concurrency 200

| Framework | Requests/sec | Duration | RAM (MB) |
| --------- | -----------: | -------: | -------: |
| Laravel V (`-prod -d new_veb`) | 9862.77 | 2.03 s | 28.29 |
| Laravel Rust (release) | 8208.22 | 2.44 s | 19.13 |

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
v run benchmarks/bench.v   # HTTP: needs servers on :8080 and :8000
v run benchmarks/suite.v   # in-process: no servers needed
```

Re-run on each commit that touches the router, `veb` integration, or build flags, and update this table.

> [!NOTE]
> Numbers vary by host and toolchain. Treat them as a smoke signal for regressions, not absolute rankings.

Next: [Deployment](deployment.md)
