# Benchmark vs Laravel Rust

Environment: Windows 11, V 0.5.2, Rust release build, localhost.

Endpoint: GET /tasks returning `[]`, 5000 requests, concurrency 100.

| Framework | Requests/sec | Duration | RAM (MB) |
|-----------|-------------:|---------:|---------:|
| Laravel V (-prod -d new_veb) | 11886.19 | 1.68 s | 20.09 |
| Laravel Rust (release) | 11434.28 | 1.75 s | 18.93 |

Notes: Laravel Rust is faster in raw throughput; Laravel V uses less memory. Re-run on each commit to track.