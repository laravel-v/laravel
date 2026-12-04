# Requests & Responses

`laravel.Context` is your request/response object. It embeds `veb.Context` and adds the application, the authenticated user, and route parameters.

## Accessing the Request

```v
// handlers/task/task.v
pub fn show(mut ctx laravel.Context) veb.Result {
    id   := ctx.param('id')          // /tasks/:id
    body := ctx.req.data             // raw request body
    auth := ctx.get_custom_header('Authorization') or { '' }
    user := ctx.user                 // set by auth middleware ('' if guest)
    _ = body; _ = auth; _ = user
    return ctx.text('task ${id}')
}
```

| Source | API |
| ------ | --- |
| Route parameter | `ctx.param('id')` |
| Raw body | `ctx.req.data` (validate length before use) |
| Header | `ctx.get_custom_header('Name') or { '' }` |
| Services | `ctx.orm()` / `ctx.cache()` / `ctx.validator()` / `ctx.queue()` / `ctx.auth()` / `ctx.config()` |
| Authenticated user | `ctx.user` |

## Returning Responses

Use `veb` helpers via the embedded context:

```v
return ctx.text('Home')          // text/plain
return ctx.json(tasks)           // application/json
return ctx.not_found()           // 404 (used by the router for misses)
return ctx.server_error(msg)     // 500
return ctx.text('Unauthorized')  // 200 + body (set status via veb as needed)
```

Middleware short-circuits the same way: return `(false, ctx.text('...'))` to stop dispatch.

## Error Shape

Validation and ORM errors are V errors (`!` / `or`). Convert them to responses at the boundary:

```v
data := validator.validate(input, rules) or {
    return ctx.text(err.msg())
}
orm.save[models.Task](task) or {
    return ctx.server_error(err.msg())
}
```

Next: [Routing](routing.md) · [Controllers](controllers.md) · [Validation](validation.md)
