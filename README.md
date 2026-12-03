# Laravel V

Laravel V is a Laravel-inspired web framework for the V programming language.
It combines V's fast compilation, memory safety, and `veb` web server with
Laravel-style routing, Eloquent-like ORM helpers, validation, caching, events,
queues, authentication helpers, and a service container.

## Create a project

```sh
curl -fsSL https://raw.githubusercontent.com/laravel-v/laravel/main/install.sh | bash -s -- my-app
```

Windows: install.ps1 provides the same scaffold from PowerShell.

From a checkout: `v run . new my-app`.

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

- [API reference](docs/api.md)
- [Goals](docs/goals.md)
- [Progress](docs/progress.md)
- [Roadmap](docs/roadmap.md)
- [Services](docs/services.md)
- [Testing](docs/testing.md)
- [Architecture](docs/architecture.md)
- [Benchmarks](docs/benchmark.md)
- [Production](docs/production.md)

Repository: https://github.com/laravel-v/laravel
Docs site: https://laravel-v.github.io/laravel/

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
| Laravel V (-prod -d new_veb) | 9862.77 | 2.03 s | 28.29 |
| Laravel Rust (release) | 8208.22 | 2.44 s | 19.13 |

Re-run `benchmarks/bench.v` on each commit to keep these numbers current.

## Notes

This implementation uses an in-memory SQLite database for the example app.
The runtime router is built on top of `veb` using a catch-all route.
```