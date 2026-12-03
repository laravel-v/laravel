# Roadmap

Where Laravel V is, and where it's going.

## Philosophy

Batteries-included but explicit: Laravel-style ergonomics, V-style safety, no globals. See [Introduction](index.md) for the full pitch.

## Shipped (v0.2.0)

- Service container and providers (`bind` / `make` / `has` / `remember` / `rebind`), `Config` store with cache files
- Runtime router on `veb` (params, wildcards, groups, middleware) + route table cache (`save/load/rehydrate`)
- SQLite ORM, multi-connection manager, migrations, rollback, seeds, `Schema` builder, `Paginator`, `filter_items`, `ModelHooks`, `Factory`
- Validation (`required|nullable|min|max|email|numeric|boolean|url|in|same|different|confirmed|regex`) + `RuleRegistry` custom rules + nested maps
- Cache (memory, file, tagged, locks), typed `Events` + `StringBus` (wildcards, queue bridge, subscribers)
- Queues (in-memory + Redis / SQS API surfaces, `JobBatch`, `JobChain`, `FailedJobStore`, `RateLimiter`, DB descriptors), sessions, workflows
- Auth tokens + refresh, bcrypt, session login, gates, `PasswordResets`, `EmailVerifier`, `RememberMe`
- Views (`{{ key }}`), `asset()` / `mix()` / Vite helpers, Inertia responses, WebSockets
- Mail (log/SMTP), filesystem (local/S3-compat), notifications (mail/database/broadcast), scheduler
- OpenAPI generation, extended CLI (`serve route:list route:cache config:cache make:seeder …`) + MCP tools
- Testing helpers (`assert_status/see/json`, `mock_service`, snapshots, fuzz suites), in-process benchmarks, searchable docs, CI

## In Progress

- Template and Inertia depth (layouts, partials)
- Vite pipeline ergonomics
- Durable workflow persistence improvements
- WebSocket coverage and examples

## Planned

- Durable Redis / SQS queue execution (descriptors exist, execution is in-memory)
- Real SMTP delivery and S3 HTTP backend (config + log/local surfaces exist)
- Docker-based database testing, Blade-equivalent engine
- Repository split (`laravel-v/orm`, `…/auth`, `…/queue`, …) once a module needs its own cadence — see [Packages](packages.md)

## In Progress

- Template and Inertia depth (layouts, partials)
- Vite pipeline ergonomics
- Durable workflow persistence improvements
- WebSocket coverage and examples

## Planned

- Durable Redis / SQS queue drivers
- Richer auth and database tooling
- Broader frontend integration

## Non-Goals

- Exact parity with every Laravel PHP feature
- Compatibility with Laravel's PHP APIs
- Bundling every possible third-party driver

Have an itch? See [Contributing](contributing.md).
