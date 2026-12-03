# Auth and Authorization

Session/token guards, abilities, and policies (adapted from Laravel Go's
`auth-and-authorization` skill).

## Guards

- Token guard: `auth.issue_token(user)` / `auth.verify_token(token)` with
  `PasswordResets`, `EmailVerifier`, `RememberMe` support in `laravel/`.
- Session guard: `auth.Session` middleware pattern (see
  `app/providers/app_service_provider.v` `auth_middleware`), which reads
  `Authorization: Bearer <token>`, verifies, and sets `ctx.user`.
- `models.CurrentUser{id, name, email}` carries identity; `is_guest()`
  means signed out.

## Protecting Routes

```v
r.group('/admin', fn (mut g laravel.RouterGroup) {
    g.middleware('auth')
    g.get('/tasks', controllers.TaskController{}.index)
})
```

Unauthenticated requests get `Unauthorized` (middleware returns `false`).
Broadcasting channel auth (`routes/channels.v`) returns `Forbidden` for
guests — 403, automatically.

## Policies

Type-safe policy functions over `CurrentUser` + model, checked at compile
time; unauthorized access returns 403. Keep each model's policy beside the
model (or in `policies/` if the project adopts one), and cover allow + deny
in `tests/feature/`.

## Social Login

OAuth entry points (Google, GitHub, Microsoft) follow the same guard
pattern: exchange code → verify → `issue_token`. See
`docs/authentication.md` for the driver wiring.
