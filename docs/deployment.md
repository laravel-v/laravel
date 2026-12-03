# Deployment

Ship Laravel V behind a reverse proxy with migrations, seeds, and workers wired up.

## Build

```sh
v -prod .
```

## Checklist

1. **Build** with `v -prod .`.
2. **Migrate** schema: `v run . migrate` (or your release binary's `migrate`).
3. **Seed** baseline data: `v run . seed` (skip or scope to safe seeds in production).
4. **Start workers**: `v run . queue:work` (via cron, supervisor, or a process manager).
5. **Serve** behind nginx / Caddy with TLS, proxying to `:8080`.
6. **Persist** SQLite to a durable path (`storage/app.sqlite`, not `:memory:`) or move to a server database.
7. **Tune** build parallelism with `VJOBS` for the host.

## Notes

- The default provider uses `':memory:'` SQLite — ideal for tests, wrong for production. Bind a file path before deploying.
- Queue drivers are in-memory; restarts drop pending jobs. Persist critical work in the [Database](database.md) or [Workflows](workflows.md) until durable drivers land.
- Re-run `benchmarks/bench.v` after changing build flags so [Benchmarks](benchmarks.md) stay honest.

Next: [Benchmarks](benchmarks.md) · [Artisan CLI](artisan.md)
