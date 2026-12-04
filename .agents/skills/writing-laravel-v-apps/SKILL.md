# Writing Laravel V Apps

Structure, Options wiring, handlers, and style for Laravel V applications
(adapted from Laravel Go's `writing-laravel-go-apps` skill).

## App Structure

```text
main.v                  # thin: laravel.run(bootstrap.options())
bootstrap/app.v         # options() + boot() + migrate() + seed()
routes/web.v            # browser routes (session, CSRF)
routes/api.v            # stateless JSON under /api
routes/channels.v       # broadcasting auth
handlers/<res>/        # plain handler functions
app/models/            # plain ORM structs (Home of models; see note)
app/controllers/       # plain per-resource verbs (tasks_index, tasks_show, ...)
jobs/                   # queued structs with handle(mut app)
events/ + listeners/    # typed events; listeners.register(mut app)
commands/               # ConsoleCommand structs, listed in all()
services/               # plain structs via services.new(app)
database/migrations|seeders|factories/
resources/js/pages/     # Inertia .tsx pages
tests/feature/          # full-stack tests through real routes
```

`models/` lives at `app/models/` (not the repo root): two directories both
declaring `module models` would collide on import. This is the one deliberate
layout divergence from Laravel Go — see `docs/laravel-go-parity.md`.

## Wiring (bootstrap/options)

```v
// bootstrap/app.v
pub fn options() laravel.Options {
    mut providers_list := []laravel.ServiceProvider{}
    providers_list << providers.AppServiceProvider{}
    return laravel.Options{
        providers: providers_list
        commands:  commands.all()
    }
}

// boot: providers + config, then route files DIRECTLY (never stored fns —
// stock 0.5.2 miscompiles them), then core routes.
pub fn boot() &laravel.Application {
    mut app := laravel.base_app(options())
    mut cfg := app.make[laravel.Config]()
    mut r := app.mut_router()
    routes.web(mut r, cfg)
    routes.api(mut r, cfg)
    routes.channels(mut r, cfg)
    laravel.register_core(mut app, '/up')
    return app
}
```

Only `bootstrap/` and `commands/` compose providers/routes via
`laravel.base_app()` + direct route calls + `register_core()`, same steps
everywhere. Framework code in `laravel/` never imports app code. Build
interface slices with append, never `[]Iface{C{}}` literals (0.5.2 parser).

## Handlers

Route files are `pub fn web(mut r &laravel.Router, cfg &laravel.Config)` —
the router and config are injected; route files never call `app.mut_router()`.
Handlers are plain functions (`handlers/` page functions,
`app/controllers/` resource verbs); no structs, no instantiation:

```v
// routes/web.v
pub fn web(mut r &laravel.Router, cfg &laravel.Config) {
    _ = cfg
    r.get('/', welcome.show)
    r.get_named('/tasks', controllers.tasks_index, 'tasks.index')
    r.post('/tasks', controllers.tasks_store)
    r.fallback(laravel.not_found_handler)
}
```

```v
// handlers/welcome/show.v
module welcome

pub fn show(mut ctx laravel.Context) veb.Result {
    return laravel.inertia_response(mut ctx, 'Welcome', {'name': 'Laravel V'}, ctx.req.url)
}
```

Handlers read services through typed accessors — never `app.make`:
`ctx.orm()`, `ctx.cache()`, `ctx.validator()`, `ctx.queue()`,
`ctx.events()`, `ctx.auth()`, `ctx.config()`; app services via
`services.from(ctx)`. See `docs/lifecycle.md` and `docs/services.md`.

Prefer explicit routes (each line can carry its own name) over
`r.resource(...)`. Name routes with `*_named` and build URLs with
`r.url_for('tasks.show', {'id': '7'})` — never concatenate paths.

Domain invariants belong on the model via `Validatable`
(`fn (t Task) validate() !` — compile-time checked); pipe rules stay for
ad-hoc request shapes.

## Style

Short cohesive functions, shallow structure, no speculative repositories or
wrappers. Comments explain *why*, never narrate *what*. `v fmt -w` before commit.
