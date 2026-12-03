# Security

Laravel V keeps authentication explicit and avoids global state.

## Tokens

`Auth` issues signed tokens with `issue_token`, verifies them with
`verify_token`, and supports refresh tokens via `issue_refresh_token` and
`refresh`. Empty users are rejected during verification.

## Passwords

Passwords are hashed with bcrypt through `hash_password` and checked with
`check_password`.

## Gates

Define named policies and call them through `Gate`:

```text
gate.define('admin', fn (app &laravel.Application, user string) bool {
    return user == 'admin'
})
if gate.allows(app, 'admin', user) { ... }
```

## Input safety

Validation rules include required, length, email, numeric, and membership
checks. Views and workflow identifiers reject path separators to prevent
traversal, and OpenAPI output escapes JSON strings.
