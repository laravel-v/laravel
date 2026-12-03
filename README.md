# Laravel V

Laravel V is a Laravel-inspired web framework for the V programming language.
It combines V's fast compilation, memory safety, and `veb` web server with
Laravel-style routing, Eloquent-like ORM helpers, validation, caching, events,
queues, authentication helpers, and a service container.

## Run

```sh
v run .
```

The example application starts on `http://localhost:8080`.

## Test

```sh
v test tests/
```

## Project Structure

```text
laravel-v/
  app/            Controllers, models, providers
  bootstrap/      Application bootstrap
  docs/           Goals, progress, roadmap, and guides
  laravel/        Framework core
  routes/         Route definitions
  tests/          V tests
  main.v          Entry point
```

## Documentation

- `docs/goals.md`
- `docs/progress.md`
- `docs/roadmap.md`
- `docs/services.md`
- `docs/testing.md`
- `docs/architecture.md`

## Example Route

```text
mut r := app.mut_router()
r.get('/tasks', controllers.TaskController{}.index)
r.post('/tasks', controllers.TaskController{}.store)
```

## Performance

Benchmark vs Laravel Rust (Windows 11, V 0.5.2, Rust release, localhost,
`GET /` returning `Home`, 20000 requests, concurrency 200):

| Framework | Requests/sec | Duration | RAM (MB) |
|-----------|-------------:|---------:|---------:|
| Laravel V (-prod -d new_veb) | 11751.61 | 1.70 s | 20.09 |
| Laravel Rust (release) | 11737.39 | 1.70 s | 19.30 |

Re-run `benchmarks/bench.v` on each commit to keep these numbers current.

## Notes

This implementation uses an in-memory SQLite database for the example app.
The runtime router is built on top of `veb` using a catch-all route.
```