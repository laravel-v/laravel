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

## Reproducing

```sh
v run benchmarks/bench.v
```

Re-run on each commit that touches the router, `veb` integration, or build flags, and update this table.

> [!NOTE]
> Numbers vary by host and toolchain. Treat them as a smoke signal for regressions, not absolute rankings.

Next: [Deployment](deployment.md)
