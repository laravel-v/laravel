# Directory Structure

Laravel V mirrors Laravel's layout, adapted to V modules.

```text
my-app/
  app/
    controllers/task_controller.v   # HTTP handlers
    models/task.v                   # ORM structs
    providers/app_service_provider.v# Service bindings + middleware
  bootstrap/
    app.v                           # boot(), migrate(), seed()
    providers.v                     # Provider registration notes
  laravel/                          # Framework core (do not edit per-app)
    application.v  router.v  orm.v  cache.v  validation.v
    events.v  queue.v  auth.v  session.v  view.v  ...
  routes/
    web.v                           # Route definitions
  tests/
    *_test.v                        # v test suite
  resources/views/                  # {{ key }} templates (created on demand)
  storage/workflows/                # Workflow JSON state (created on demand)
  public/build/                     # Built Vite assets + manifest.json
  main.v                            # Entry point + artisan CLI
  v.mod                             # Module name + version
```

## The App Directory

- `app/controllers/` — structs with handler methods. Each method takes `mut ctx laravel.Context` and returns `veb.Result`. See [Controllers](controllers.md).
- `app/models/` — plain structs with ORM tags. See [Database](database.md).
- `app/providers/` — `register()` binds services into the container; `boot()` registers middleware. See [Architecture](architecture.md).

## The Bootstrap File

`bootstrap/app.v` owns application lifecycle:

```v
pub fn boot() &laravel.Application {
    app := laravel.new_application()
    app.register_provider(providers.AppServiceProvider{})
    app.boot()
    routes.web(app)
    return app
}
```

`migrate()` creates tables, `seed()` inserts sample data. Both are called by the CLI (`v run . migrate`).

## The Routes Directory

All HTTP routes live in `routes/web.v`:

```v
pub fn web(app &laravel.Application) {
    mut r := app.mut_router()
    r.get('/tasks', controllers.TaskController{}.index)
    r.post('/tasks', controllers.TaskController{}.store)
}
```

## The Framework Directory

`laravel/` is the framework. Prefer its public API (`new_*`, `bind` / `make`, `Router`, `Context`) over reaching into internals. Full surface: [API Reference](api.md).

## Next Steps

[Architecture](architecture.md) · [Routing](routing.md) · [Testing](testing.md)
