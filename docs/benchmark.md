# Benchmark vs Laravel Rust

Environment: Windows 11, V 0.5.2, Rust release build, localhost.

Endpoint: GET /tasks returning `[]`, 5000 requests, concurrency 100.

| Framework | Requests/sec | Duration | RAM (MB) |
|-----------|-------------:|---------:|---------:|
| Laravel V (-prod -d new_veb) | 10578.55 | 1.89 s | 20.34 |
| Laravel Rust (release) | 10601.24 | 1.89 s | 14.02 |

Notes: Laravel Rust is faster in raw throughput; Laravel V uses less memory. Re-run on each commit to track.