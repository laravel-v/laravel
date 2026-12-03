# Routing

Define routes in `routes/web.v` against the application router. The router dispatches through a `veb` catch-all handler.

## Basic Routes

```v
mut r := app.mut_router()
r.get('/tasks', handler)
r.post('/tasks', handler)
r.put('/tasks/:id', handler)
r.patch('/tasks/:id', handler)
r.delete('/tasks/:id', handler)
```

Handlers are `HandlerFn`: `fn (mut ctx laravel.Context) veb.Result`. Controller methods qualify directly:

```v
r.get('/tasks', controllers.TaskController{}.index)
r.post('/tasks', controllers.TaskController{}.store)
```

For explicit method lists or middleware, use `add`:

```v
r.add('GET', '/health', health_handler, []string{})
r.add('POST', '/secure', secure_handler, ['auth'])
```

> [!NOTE]
> Paths are normalized: a missing leading `/` is added, and a trailing `/` (except root) is stripped.

## Route Parameters

Segments starting with `:` are named parameters:

```v
r.get('/tasks/:id', fn (mut ctx laravel.Context) veb.Result {
    id := ctx.param('id')
    return ctx.text('task ${id}')
})
```

A trailing `:name...` captures the rest of the path:

```v
r.get('/files/:path...', file_handler)
// /files/a/b/c → ctx.param('path') == 'a/b/c'
```

Query strings are stripped before matching and remain available via `veb.Context`.

## Route Groups

Groups share a prefix and middleware. They nest, with children inheriting both:

```v
r.group('/admin', fn (mut g laravel.RouterGroup) {
    g.middleware('auth')
    g.get('/tasks', controllers.TaskController{}.index)
    g.group('/v1', fn (mut v1 laravel.RouterGroup) {
        v1.get('/stats', stats_handler) // → /admin/v1/stats
    })
})
```

`RouterGroup` supports `get`, `post`, `put`, `patch`, `delete`, `middleware(name)`, and nested `group()`.

## Global Middleware

`use()` sets middleware names applied to subsequently registered routes:

```v
r.use(['log'])
r.get('/a', a_handler) // has 'log'
```

Prefer group middleware for scoped behavior; see [Middleware](middleware.md).

## Listing Routes

```v
for route in app.mut_router().routes() {
    println('${route.method} ${route.path}')
}
```

`routes()` feeds directly into OpenAPI generation — see [OpenAPI](openapi.md).

```v
json := laravel.openapi_json('Tasks API', app.mut_router().routes())
```

Next: [Middleware](middleware.md) · [Controllers](controllers.md) · [Requests & Responses](requests-responses.md)
