# Benchmark vs Laravel Rust

Environment: Windows 11, V 0.5.2, Rust release build, localhost.

Endpoint: GET /tasks returning `[]`, 5000 requests, concurrency 100.

| Framework | Requests/sec | Duration | RAM (MB) |
|-----------|-------------:|---------:|---------:|
| Laravel V (-prod -d new_veb) | 10761.84 | 1.86 s | 20.10 |
| Laravel Rust (release) | 9917.01 | 2.02 s | 19.88 |

Notes: Laravel Rust is faster in raw throughput; Laravel V uses less memory. Re-run on each commit to track.