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
app/controllers/       # struct handlers (alternative to handlers/)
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
        routes: laravel.Routes{
            web:      routes.web
            api:      routes.api
            channels: routes.channels
            health:   '/up'
        }
        providers: providers_list
        commands:  commands.all()
    }
}
```

Only `bootstrap/` and `commands/` compose providers/routes
(`commands.boot_app/1` is the single composition root). Framework code in
`laravel/` never imports app code. Build interface slices with append, never
`[]Iface{C{}}` literals (0.5.2 parser).

## Handlers

Prefer plain functions in `handlers/<resource>/` for CRUD; use
`app/controllers/` structs when behavior is shared:

```v
// handlers/welcome/show.v
module welcome

pub fn show(mut ctx laravel.Context) veb.Result {
    return laravel.inertia_response(mut ctx, 'Welcome', {'name': 'Laravel V'}, ctx.req.url)
}
```

Resource routes: `r.resource('/tasks', c.index, c.show, c.store, c.update, c.destroy)`
(pass bound method values directly as call args — never store in variables on 0.5.2).

## Style

Short cohesive functions, shallow structure, no speculative repositories or
wrappers. Comments explain *why*, never narrate *what*. `v fmt -w` before commit.
