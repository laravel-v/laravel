# Architecture

How a Laravel V application boots, handles a request, and shares services — without globals.

## Request Lifecycle

1. `main.v` calls `bootstrap.boot()`.
2. `boot()` creates an `Application`, registers `AppServiceProvider`, boots providers, and registers routes.
3. `laravel.new_app(app)` wraps the application in a `veb` app.
4. A catch-all `veb` route (`/:path...`) forwards every request to `Router.dispatch()`.
5. `Router.dispatch()` runs matching middleware, then the handler.

```v
app := bootstrap.boot()
mut veb_app := laravel.new_app(app)
veb.run_at[laravel.App, laravel.Context](mut veb_app, port: 8080)!
```

Because dispatch is just a function call, tests can invoke it without a socket — see [Testing](testing.md).

## Service Container

The container stores one instance per type, keyed by type name. There are no globals: the `&Application` is threaded through `Context` and handlers.

```v
// Bind (typically in a provider — a composition root)
app.bind[laravel.Cache](laravel.new_cache())

// Resolve in handlers via typed accessors — never app.make in app code:
cache := ctx.cache()
cache.put('key', 'value', 60)

// Guard
if app.has[laravel.Queue]() {
    // ...
}
```

`make[T]()` panics if the service was never bound. Bind everything your routes need in `register()`; read it back through `ctx.orm()`, `ctx.cache()`, `ctx.validator()`, `ctx.events()`, `ctx.queue()`, `ctx.auth()`, `ctx.config()`.

## Service Providers

A provider has two phases, mirroring Laravel:

```v
pub struct AppServiceProvider {}

pub fn (p AppServiceProvider) register(mut app laravel.Application) {
    // Bind services: ORM, Cache, Validator, Events, Queue, Auth...
}

pub fn (p AppServiceProvider) boot(mut app laravel.Application) {
    // Register middleware, gates, event listeners...
    mut router := app.mut_router()
    router.register_middleware('auth', auth_middleware)
}
```

Register providers in order in `bootstrap/app.v` via `laravel.Options{ providers: [...] }`. `boot()` is called on each provider after all `register()` calls; route files then receive the router (`mut r &Router`) and config — see [Routing](routing.md).

## Facades

Facades are thin helpers that resolve a service from an explicit `&Application` — no static state:

```v
orm       := laravel.app_orm(app)
cache     := laravel.app_cache(app)
validator := laravel.app_validator(app)
events    := laravel.app_events(app)
queue     := laravel.app_queue(app)
auth      := laravel.app_auth(app)
router    := laravel.app_router(app)
```

Prefer `ctx.orm()`, `ctx.cache()`, `ctx.validator()` and friends inside handlers and middleware; `app.make[T]()` stays in composition roots. Facades are shortcuts for the same lookup.

## Context

`laravel.Context` embeds `veb.Context` and adds:

| Field / Method | Purpose |
| -------------- | ------- |
| `ctx.app &Application` | Resolve services inside a handler |
| `ctx.user string` | Set by auth middleware, read by handlers/gates |
| `ctx.params map[string]string` | Route parameters |
| `ctx.param('id')` | Read one route parameter |

See [Requests & Responses](requests-responses.md).

## Next Steps

[Routing](routing.md) · [Middleware](middleware.md) · [Controllers](controllers.md)
