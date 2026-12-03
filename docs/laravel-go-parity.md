# Laravel Go Parity

What Laravel V took from the official [Laravel Go](https://github.com/laravel/go)
framework, what was deliberately adapted, and what is still missing. Kept
current: update this file with every change that moves a row.

## Adopted 1:1

| Laravel Go | Laravel V | Where |
| ---------- | --------- | ----- |
| `laravel.Run(bootstrap.Options())` | `laravel.run(bootstrap.options())` | `laravel/options.v`, `bootstrap/app.v`, `main.v` |
| `Routes{Web, API, Channels, Health}` | `laravel.Routes{web, api, channels, health}` | `laravel/options.v`, `routes/` |
| `routes/web.go, api.go, channels.go` | `routes/web.v, api.v, channels.v` | `routes/` (+ `/up` health route) |
| `handlers/<res>/` packages | `handlers/<res>/` modules | `handlers/welcome/show.v` |
| Plain-struct jobs with `handle` | `laravel.Job` + `handle(mut app)` | `jobs/`, `laravel/queue.v` |
| Typed events + listeners | `listen[T]` / `dispatch` + `listeners.register` | `events/`, `listeners/`, `laravel/events.v` |
| `commands/` + artisan registry | `ConsoleCommand` + `commands.all()` | `commands/`, `laravel/contracts.v` |
| Forward-only compiled migrations | `run_all()` schema builders | `database/migrations/` |
| Seeders + factories | `run_all()` seeders, pure factory fns | `database/seeders/`, `database/factories/` |
| Feature tests through real routes | `test_request` (no listener) | `tests/feature/` |
| Inertia pages in `resources/js/pages` | Same | `resources/js/pages/Welcome.tsx` |
| `AGENTS.md`, `CLAUDE.md`, `.agents/skills/` | Same | repo root, `.agents/skills/` |
| Benchmarks in CI | `bench.yml` + `benchmarks/suite.v` | `laravel-go-bench`, `benchmarks/` |

## Deliberately Adapted (V Constraints)

| Area | Laravel Go | Laravel V | Why |
| ---- | ---------- | --------- | --- |
| Entry casing | `laravel.Run(bootstrap.Options())` | `laravel.run(bootstrap.options())` | V bans uppercase fn names |
| Models home | root `models/` | `app/models/` | Two `module models` dirs would collide on import |
| Service access | `services.From(ctx)` globals | `services.new(app)`, `app.make[T]() &T` | No globals; container returns shared heap refs |
| Resource routes | `Route::resource` magic | `r.resource(path, c.index, c.show, c.store, c.update, c.destroy)` | Explicit handler list; method values passed directly (0.5.2 C-backend bug forbids storing them) |
| Interface slices | `[]iface{c{}}` literals | append-built (`mut out := []Iface{}; out << C{}`) | 0.5.2 parser rejects interface literals |
| Fallback | framework default 404 | `r.fallback(handler)` opt-in | Explicit over implicit; default stays 404 |
| ORM writes | generic `save[T]` per model | `save[Task]` + `exec_raw` for other models | Stock 0.5.2 instantiates generic `sql insert` once per binary; `select` (`all`/`find`) is unaffected |

## Still Missing

Execution gaps where the API surface exists but the backend is not yet real
(see also [Roadmap](roadmap.md)):

- **Queue drivers**: database/Redis/SQS descriptors exist; execution is
  in-memory. Durable cross-process execution is the next milestone.
- **SMTP delivery**: validates + logs; no live send yet.
- **S3 filesystem**: local-backed mirror; no HTTP backend yet.
- **Broadcasting**: channel auth + in-process dispatch exist; no Reverb-style
  WebSocket server yet (see `laravel/websocket.v`).
- **Inertia SSR / deferred / live props**: payload + versioning exist;
  server-side rendering pipeline is future work.
- **Repository split**: `module_manifests()` documents 13 modules; they still
  ship in-tree (see [Packages](packages.md) for the deferred-split decision).

## Verification

Parity is enforced by `tests/feature/app_boot_test.v` (Options boot, health,
welcome, resource CRUD, API, channel auth allow/deny, 404 fallback, job +
listener delivery, services, factories) and the CI loop pinned to stock V
0.5.2. When adding a Laravel Go feature, add its row here, its test in
`tests/feature/`, and its guide under `.agents/skills/`.
