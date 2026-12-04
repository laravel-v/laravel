# Changelog

## Unreleased

## v0.5.0 - 2026-12-04

Unified org-wide release: every `laravelv/*` repo tagged `v0.5.0`.
Standalone packages import as `laravelv.<pkg>` (dotted `v.mod` names,
`.vmodules/laravelv/<pkg>` installs); `broadcasting` module aligned to its
repo name. All checkout pins and `v.mod` versions set to `0.5.0`.

- Go-parity layout (Laravel Go has no `app/`): `app/models/` →
  top-level `models/`, `app/controllers/` → `handlers/task/` (plain
  `task.index/show/store/update/destroy` fns), `app/providers/` →
  top-level `providers/`; `bootstrap/providers.v` stub and `app/app.v`
  removed. `make:controller` → `make:handler` (writes
  `handlers/<name>/`), generators/MCP tools scan the new paths.
  `public/favicon.ico` + `storage/` skeleton (`.gitignore` stubs) added.
  Org rename fallout fixed everywhere: `laravel-v/*` → `laravelv/*`,
  bench repo `laravel-go-bench` → `benchmark`, CI pins
  `laravelv/framework@v0.5.0`. All gates green: `fmt -l`, `vet`,
  `-check`, 11/11 `tests/`, in-process bench, docs build.
- Explicit dependencies over container reach-in: typed `ctx` accessors
  (`ctx.orm()/.cache()/.validator()/.events()/.queue()/.auth()/.config()/.router()`),
  `ctx.param()` returns `?string`, middleware declared in `Options.middleware`
  and applied at boot, listeners registered explicitly in `boot()`, jobs
  carry dependencies on the struct (set at dispatch), `Validatable` models,
  `services.from(ctx)` + `Services` struct, new [Request Lifecycle](docs/lifecycle.md)
  and [Services](docs/services.md) guides. `app.make`/`mut_router` remain only
  in composition roots (`bootstrap/`, `commands/`, providers, test setup).
- Routing refactor (Laravel Go clarity, V-correct mechanics): route files are
  `pub fn web(mut r &laravel.Router, cfg &laravel.Config)` — router and config
  injected, no `app.mut_router()` in route files (`&Router`, not a value copy,
  because appends must propagate). Handlers are plain functions
  (`controllers.tasks_index`, ...); no controller structs or instantiation.
  Named routes via `r.get_named(...)` (+ put/post/patch/delete) with
  `r.url_for(name, params)`; declarative `r.fallback(laravel.not_found_handler)`
  with no `veb` import in route files. Composition is `laravel.base_app()` +
  direct route calls + `laravel.register_core()`, shared by `boot()`,
  console boot, and `laravel.run(app, opts)`. Route functions are never
  stored as values: stock V 0.5.2 miscompiles stored cross-module
  `fn (mut &Router, ...)` (runtime crash; direct calls are fine). Requires
  framework v0.3.1 (v0.2.0's stored-`RouteSet` and v0.3.0's `mut`-on-`&`
  parameter both crash at runtime on stock 0.5.2 — do not use).
- Laravel Go alignment: `laravel.run()` entry point with explicit `Options`
  (`laravel/options.v`); `main.v` boots then runs.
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