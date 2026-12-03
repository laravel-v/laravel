# Middleware

Middleware runs before a route handler. A middleware may allow the request to
continue or return a response that stops dispatch.

## Defining middleware

```text
router.register_middleware('auth', fn (mut ctx laravel.Context) (bool, veb.Result) {
    token := ctx.get_custom_header('Authorization') or { '' }
    if token == '' {
        return false, ctx.text('Unauthorized')
    }
    return true, veb.no_result()
})
```

## Applying middleware

Pass middleware names to `add`, or attach them to a route group. `router.use`
sets global middleware for subsequently registered routes.

## Authentication middleware

The example provider verifies tokens with the `Auth` service and stores the
resolved user on `ctx.user`. Invalid or missing tokens receive a plain text
`Unauthorized` response.
