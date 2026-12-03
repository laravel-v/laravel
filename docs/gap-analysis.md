# Gap Analysis (v0.1.x → v0.2.0)

Audit snapshot that drove this upgrade. Kept as a record; status reflects the v0.2.0 release.

## Structure

| Area | Was | Now |
| ---- | --- | --- |
| Core layout | Single `laravel/` dir, implicit extension | `contracts.v` (ConsoleCommand, EventSubscriber, ModuleManifest), `config.v`, container `remember/forget/rebind` |
| Packaging | No module story | `module_manifests()` lists 13 modules; [Packages](packages.md) documents the deferred-split decision |
| CLI | `migrate seed make:* queue:work mcp new` | + `serve route:list route:cache route:clear config:cache config:clear make:seeder` |

## Performance

| Area | Was | Now |
| ---- | --- | --- |
| Route caching | None | `save_cache/load_cache/rehydrate/to_table` |
| Container caching | Manual bind only | `remember(factory)` singleton memoization |
| Benchmarks | One HTTP script needing 2 servers | + in-process `benchmarks/suite.v` (router, container, validation, ORM) |
| Results | 9862 req/s HTTP (baseline, V-vs-Go history now tracked in laravel-v/laravel-go-bench) | In-process: ~35k router disp/s, ~3.9M container/s, ~198k validation/s, ~200k ORM inserts/s; HTTP numbers published by bench CI |

## Features (missing → added)

- Validation: `boolean url same different confirmed regex nullable` + `RuleRegistry` custom rules + nested `flatten/validate_nested`.
- Events: `StringBus` named events, trailing-`*` wildcards, `bridge_to_queue`, `EventSubscriber` interface.
- Queues: `JobBatch`, `JobChain`, `FailedJobStore`, `RateLimiter`, `DatabaseQueueDescriptor`.
- Auth: `PasswordResets`, `EmailVerifier`, `RememberMe`.
- ORM: `Schema` builder, `Paginator`, `filter_items`, `ModelHooks`, `Factory`.
- Cache: `FileCache`, `TaggedCache`, `CacheLock`.
- Testing: `assert_status/assert_see/assert_json_field`, `mock_service`, `Snapshot`, deterministic router + validation fuzz.
- New: `Config`, `Console`, `Filesystem` (+S3-compat), `LogMailer/SmtpMailer/MailerService`, `DatabaseChannel/Notifier`, `Scheduler`.

## Still Missing (see [Roadmap](roadmap.md))

Durable Redis/SQS execution (API surfaces exist, execution is in-memory), real SMTP delivery (validates + logs), S3 HTTP backend (local mirror), Blade-equivalent engine (`{{ key }}` only), Docker-based DB testing, mail/database broadcast beyond log + memory.

## Documentation

Restructured into Getting Started / Architecture / Basics / Digging Deeper / Security / Database / Tools / Project with 40 pages, 4 tutorials, a PHP→V migration guide, packages decision record, searchable site, and CI (`test + fmt -l + vet + benchmarks`).
