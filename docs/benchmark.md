# Benchmark vs Laravel Rust

Environment: Windows 11, V 0.5.2, Rust release build, localhost.

Endpoint: GET /tasks returning `[]`, 5000 requests, concurrency 100.

| Framework | Requests/sec | Duration | RAM (MB) |
|-----------|-------------:|---------:|---------:|
| Laravel V (-prod -d new_veb) | 9862.77 | 2.03 s | 28.29 |
| Laravel Rust (release) | 8208.22 | 2.44 s | 19.13 |

Notes: Laravel Rust is faster in raw throughput; Laravel V uses less memory. Re-run on each commit to track.