# Testing Laravel V Apps

Feature tests, database refresh, fakes, and mocks (adapted from Laravel Go's
`testing-laravel-go-apps` skill).

## Feature Tests

Full-stack tests through real routes, middleware, and policies — no network
listener. Put them in `tests/feature/`:

```v
fn test_api_tasks() {
    app := bootstrap.boot()
    mut orm := app.make[laravel.ORM]()
    migrations.run_all(mut orm) or { panic(err) }  // non-provider tables
    laravel.test_request(app, 'POST', '/tasks', 'api-task') or { panic(err) }
    ctx := laravel.test_request(app, 'GET', '/api/tasks', '') or { panic(err) }
    laravel.assert_status(ctx, 200)
    laravel.assert_see(ctx, 'api-task')
}
```

`test_request(app, method, url, data)` plus `test_request_with_headers(...)`
for `Authorization` headers. Assert with `assert_status` / `assert_see` /
`assert_json_field`. Every provider-boot table exists; run `migrations`
for the rest (fresh in-memory-equivalent state per boot).

## Fakes and Mocks

- Subsystem fakes over real behavior: push jobs then `q.work(mut app)`;
  dispatch events then read back container state (cache keys, ORM rows).
- `mock_service[T](mut app, svc)` swaps a container binding (facade mocking);
  resolve afterwards with `app.make[T]()`.
- `Snapshot` captures state for regression asserts (see `docs/testing.md`).

## Rules

Verify with real tests, not throwaway scripts. Extend the deterministic
router/validation fuzz matrices for new routes/rules. Never commit
`resources/` output files created by tests (git-ignored). Keep the suite at
11 files green: `v test tests/` must report all passing.
