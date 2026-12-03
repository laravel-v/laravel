# OpenAPI

Generate a minimal OpenAPI 3.0 document directly from your registered routes. No annotations needed.

## Generating a Document

```v
routes := app.mut_router().routes()
json := laravel.openapi_json('Tasks API', routes)
```

Serve it from a route:

```v
r.get('/openapi.json', fn (mut ctx laravel.Context) veb.Result {
    routes := ctx.app.mut_router().routes()
    return ctx.json(laravel.openapi_json('Tasks API', routes))
})
```

Output shape:

```json
{"openapi":"3.0.0","info":{"title":"Tasks API","version":"0.1.0"},"paths":{"/tasks":{"get":{"summary":"/tasks"}}}}
```

Each route contributes `paths[path][method].summary = path`. Titles and paths are JSON-escaped.

> [!TIP]
> Combine with `route_list` ([Artisan CLI](artisan.md)) to verify your published surface before sharing the spec.

Next: [Routing](routing.md) · [Testing](testing.md)
