# Middleware

Middleware runs before a route handler. Return `false` to stop dispatch with your own response.

## Defining Middleware

A `MiddlewareFn` takes `mut ctx laravel.Context` and returns `(bool, veb.Result)`:

```v
fn auth_middleware(mut ctx laravel.Context) (bool, veb.Result) {
    mut token := ctx.get_custom_header('Authorization') or { '' }
    if token.starts_with('Bearer ') {
        token = token.all_after('Bearer ')
    }
    auth := ctx.app.make[laravel.Auth]()
    user := auth.verify_token(token) or {
        return false, ctx.text('Unauthorized')
    }
    ctx.user = user
    return true, veb.no_result()
}
```

Register it by name, typically in a provider's `boot()`:

```v
mut router := app.mut_router()
router.register_middleware('auth', auth_middleware)
```

## Applying Middleware

| Scope | How |
| ----- | --- |
| Single route | `r.add('GET', '/admin', h, ['auth'])` |
| Group | `g.middleware('auth')` inside `r.group(...)` |
| Global (subsequent routes) | `r.use(['log'])` |

Unknown middleware names are skipped silently, so typo-check names in tests via `router.routes()`.

## Example: Group Protection

```v
r.group('/admin', fn (mut g laravel.RouterGroup) {
    g.middleware('auth')
    g.get('/tasks', controllers.TaskController{}.index)
})
```

The example `AppServiceProvider` ships an `auth` middleware that verifies an `Auth` token (optionally `Bearer`-prefixed) and stores the user on `ctx.user`. Missing or invalid tokens get a plain-text `Unauthorized` response.

## Writing Good Middleware

- Keep it small: authenticate, authorize, or normalize — then delegate to the handler.
- Use `ctx.app.make[T]()` for services; never stash request state in module globals.
- Return `veb.no_result()` on success; only construct a `Result` when short-circuiting.

Next: [Routing](routing.md) · [Controllers](controllers.md) · [Authentication](authentication.md)
