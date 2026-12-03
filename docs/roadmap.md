# Roadmap

Where Laravel V is, and where it's going.

## Philosophy

Batteries-included but explicit: Laravel-style ergonomics, V-style safety, no globals. See [Introduction](index.md) for the full pitch.

## Shipped

- Service container and providers (`bind` / `make` / `has`)
- Runtime router on `veb` (params, wildcards, groups, middleware)
- SQLite ORM, multi-connection manager, migrations, rollback, seeds
- Validation (`required|min|max|email|numeric|in`), cache, typed events
- Queues (in-memory + Redis / SQS API surfaces), sessions, workflows
- Auth tokens + refresh tokens, bcrypt hashing, session login, gates/policies
- Views (`{{ key }}`), `asset()` / `mix()` / Vite helpers, Inertia responses, WebSockets
- OpenAPI generation from routes
- Artisan-style CLI + MCP tools (`migrate`, `seed`, `make:*`, `queue:work`, `route_list`, …)
- Example task app, test suite, docs site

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
