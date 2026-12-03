# Benchmark vs Laravel Rust

Environment: Windows 11, V 0.5.2, Rust release build, localhost.

Endpoint: GET /tasks returning `[]`, 5000 requests, concurrency 100.

| Framework | Requests/sec | Duration | RAM (MB) |
|-----------|-------------:|---------:|---------:|
| Laravel V (-prod -d new_veb) | 11751.61 | 1.70 s | 20.09 |
| Laravel Rust (release) | 11737.39 | 1.70 s | 19.30 |

Notes: Laravel Rust is faster in raw throughput; Laravel V uses less memory. Re-run on each commit to track.