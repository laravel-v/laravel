# Laravel V API Reference

This reference covers every public API exposed by the `laravel` module and the
example application. All types live in module `laravel` unless noted.

## Application & container

- `new_application() &Application` — create an empty application.
- `(app &Application) bind[T](service T)` — bind a service by type name.
- `(app &Application) make[T]() T` — resolve a bound service; panics if missing.
- `(app &Application) has[T]() bool` — check whether a service is bound.
- `(app &Application) mut_router() &Router` — mutable router reference.
- `(mut app Application) register_provider(p ServiceProvider)` — register a provider.
- `(mut app Application) boot()` — boot all registered providers.

`ServiceProvider` interface: `register(mut app Application)`, `boot(mut app Application)`.

## Facades

`app_router`, `app_orm`, `app_cache`, `app_validator`, `app_events`, `app_queue`,
`app_auth` — resolve services from an `&Application` without globals.

## Router

- Types: `Route`, `Router`, `RouterGroup`, `HandlerFn`, `MiddlewareFn`.
- `new_router(app &Application) Router`
- `register_middleware(name string, mw MiddlewareFn)`
- `use(names []string)` — global middleware for subsequent routes.
- `get`, `post`, `put`, `patch`, `delete` on `Router` and `RouterGroup`.
- `group(prefix string, cb fn (mut RouterGroup))` on both.
- `add`, `add_with` — register arbitrary methods/paths.
- `dispatch(mut ctx Context) veb.Result` — match and run a route.
- `(r &Router) routes() []Route` — list registered routes.
- `new_app(application &Application) App` — wrap an app for `veb`.

`Context` embeds `veb.Context` and adds `app`, `user`, `params`;
`param(name string) string` reads a route parameter.

## ORM

- `new_orm(path string) !ORM`
- `exec_raw(sql_stmt string) !`
- `create_table[T]() !`
- `save[T](item T) !`
- `all[T]() []T`
- `find[T](id int) !T`

## Cache

- `new_cache() Cache`
- `put(key, value string, seconds int)` — `seconds <= 0` means no expiry.
- `get[T](key string) ?T` — supports `string`, `int`, `bool`, `f64`.
- `forget(key string)`, `flush()`, `has(key string) bool`, `keys() []string`.

## Validation

`new_validator()`, `validate(data, rules map[string]string) !map[string]string`.
Rules: `required`, `min:n`, `max:n`, `email`, `numeric`, `in:a,b,c`.

## Events

`new_events()`, `listen[T](handler fn (&Application, T))`,
`dispatch[T](app &Application, event T)`.

## Queues

`Queue` (`new_queue`, `push`, `work`) with `Job` interface
`handle(mut app Application)`. `RedisQueue` and `SQSQueue` provide compatible
API surfaces for queue drivers.

## Auth

- `new_auth()`
- `issue_token(user)`, `verify_token(token) ?string`, `check_token(token) bool`,
  `user_from_token(token) ?string`
- `issue_refresh_token`, `verify_refresh_token`, `refresh`
- `hash_password`, `check_password`
- `login(mut session, user)`, `logout(mut session)`, `user(session) ?string`
- `Gate`: `new_gate`, `define`, `policy`, `allows`, `deny`, `authorize`.

## Sessions

`new_session`, `put`, `get`, `forget`, `has`, `all`, `flush`.

## Views & assets

- `new_view()`, `render(name, data) string` — `{{ key }}` templates.
- `asset(path)`, `mix(manifest, asset)`, `vite_asset`, `vite_scripts`, `vite_hot`,
  `vite_dev`.

## Workflows

`new_workflow(id)`, `set`, `get`, `has`, `keys`, `delete`, `exists`, `reset`,
`save`, `load`.

## Migrations

`run_migrations(mut orm, dir)`, `run_rollback(mut orm, dir)`,
`run_seeds(mut orm, dir)`.

## OpenAPI

`openapi_json(title string, routes []Route) string`.

## Inertia

`InertiaPage`, `inertia_response(mut ctx, component, props, url)`.

## Database manager

`new_database()`, `(mut db) add(name, orm)`, `connection(name) ?ORM`, `has(name)`.

## WebSockets

`new_websocket_server(port, route)`, `on_connect`, `on_message`, `on_close`,
`set_ping_interval`, `get_ping_interval`, `listen`.

## Testing

`test_request(app, method, url, data) !&veb.Context` — dispatch without a listener.

## Artisan MCP

Run `v run . mcp`. Tools include `migrate`, `seed`, `make_controller`,
`make_model`, `queue_work`, `route_list`, `app_info`, `model_list`,
`controller_list`, `view_list`, `workflow_list`, `queue_status`.
