# Validation and Input

Request validation with composable pipe rules (adapted from Laravel Go's
`validation-and-input` skill).

## Basic Rules

**Handlers read services through typed accessors, never the container:**

```v
validator := ctx.validator()
data := validator.validate({'title': ctx.req.data}, {'title': 'required|max:255'}) or {
    return ctx.text(err.msg())
}
```

Supported: `required | nullable | min:n | max:n | email | numeric | boolean |
url | in:a,b,c | same:other | different:other | confirmed | regex:pattern`.
Unknown rule names are ignored so custom registries layer cleanly on top.

## Controller Pattern

Validate first, then build the model from the *returned* map (it is the
validated input — use `data['title']`, never raw `ctx.req.data`, downstream).
Length-guard raw bodies before validating (`ctx.req.data.len > 255`).

## Custom and Nested Rules

- `validation_custom.v`: `RuleRegistry` for app-specific rules.
- Nested payloads: `flatten` + `validate_nested` (see `docs/validation.md`).
- Deterministic coverage: `tests/router_fuzz_test.v` /
  `validation_fuzz_test.v` exhaust rule combinations — extend the matrices,
  don't add one-off asserts.

Validation errors are plain `error` values rendered with `ctx.text(...)`;
API handlers should keep the `field reason` message format stable (feature
tests assert on it).
