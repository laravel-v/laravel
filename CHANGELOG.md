# Changelog

## Unreleased

- Laravel Go alignment: `laravel.run(bootstrap.options())` entry point with
  `Routes{web, api, channels, health}` (`laravel/options.v`); `main.v` is thin.
- Router: `resource()` CRUD registration and `fallback()` handler.
- App layout: `handlers/`, `jobs/`, `events/`, `listeners/`, `commands/`,
  `services/`, `database/{migrations,seeders,factories}`,
  `resources/js/pages/`, `tests/feature/` (+ `Post`, `CurrentUser` models).
- Console: commands moved to `commands/` (`ConsoleCommand` + `all()` registry,
  single `boot_app` composition root); `make:seeder` emits seeder stubs.
- Channel auth routes (`routes/channels.v`), `/up` health route, welcome handler.
- Agent support: rewritten `AGENTS.md`, new `CLAUDE.md`, 7 `.agents/skills/`.
- Docs: new [Laravel Go Parity](docs/laravel-go-parity.md) checklist.

## 0.2.0

- Added CLI commands.
- Added views, sessions, password hashing, workflows, migrations,
  and OpenAPI helpers.
- Added auth gates and additional tests.

## 0.1.0

- Initial Laravel V framework implementation.
- Service container and providers.
- Runtime router, groups, and middleware.
- SQLite ORM helpers.
- Cache, validation, events, queues, and auth.
- Example application and tests.