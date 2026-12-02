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

## Notes

This implementation uses an in-memory SQLite database for the example app.
The runtime router is built on top of `veb` using a catch-all route.
```