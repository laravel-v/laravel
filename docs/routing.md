# Routing

The router dispatches requests through a `veb` catch-all handler. Routes are
registered against the application router.

## Basic routes

```text
mut router := app.mut_router()
router.get('/tasks', handler)
router.post('/tasks', handler)
router.put('/tasks/:id', handler)
router.patch('/tasks/:id', handler)
router.delete('/tasks/:id', handler)
```

## Route parameters

Segments beginning with `:` are named parameters. Read them from the context:

```text
id := ctx.param('id')
```

Wildcard tails such as `/files/:path...` capture the remaining path.

## Route groups

Groups share a prefix and a middleware list:

```text
router.group('/admin', fn (mut g laravel.RouterGroup) {
    g.middleware('auth')
    g.get('/tasks', handler)
})
```

Groups can be nested, and each child inherits its parent's prefix and middleware.

## Listing routes

`router.routes()` returns every registered `Route`, which can be fed to
`laravel.openapi_json` for API documentation.
