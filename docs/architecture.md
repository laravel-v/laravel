# Laravel V Architecture

## Layers

1. Application and service container
2. HTTP runtime router on top of `veb`
3. Core services: ORM, cache, validation, events, queues, auth
4. Service providers
5. Example application code

## Request lifecycle

1. `main.v` calls `bootstrap.boot()`.
2. `bootstrap.boot()` creates an `Application`, registers
   `AppServiceProvider`, boots providers, and registers routes.
3. `laravel.new_app(app)` wraps the application in a `veb` app.
4. The catch-all route dispatches every request to `Router.dispatch`.
5. `Router.dispatch` runs middleware and the matching handler.

## Service container

Services are stored by type name. Use:

```text
app.bind[laravel.Cache](laravel.new_cache())
cache := app.make[laravel.Cache]()
```

## Routing

Routes are registered against a mutable router:

```text
mut r := app.mut_router()
r.get('/tasks', controllers.TaskController{}.index)
r.post('/tasks', controllers.TaskController{}.store)
```

Route groups support prefixes and middleware:

```text
r.group('/admin', fn (mut g laravel.RouterGroup) {
    g.middleware('auth')
    g.get('/tasks', controllers.TaskController{}.index)
})
```