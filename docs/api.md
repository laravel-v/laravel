# API Reference

Every public symbol in module `laravel`, plus the example application surface. For guides, start with [Architecture](architecture.md); this page is the lookup table.

## Application & Container

```v
app := laravel.new_application() &Application
app.bind[T](service T)            // composition roots only (providers, boot, commands, tests)
app.make[T]() &T                  // shared heap ref; panics when unbound
app.has[T]() bool
mut r := app.mut_router() &Router
mut app.register_provider(p ServiceProvider)
mut app.boot()                    // calls boot() on providers in order
```

Application code never calls `make` directly: handlers and middleware use
typed accessors — `ctx.orm()`, `ctx.cache()`, `ctx.validator()`,
`ctx.events()`, `ctx.queue()`, `ctx.auth()`, `ctx.config()`, `ctx.router()` —
and app services via `services.from(ctx)`.

## Options & Run (Laravel Go entry point)

```v
pub struct Options {
pub mut:
    providers []ServiceProvider
    commands  []ConsoleCommand
}
mut app := bootstrap.boot()              // base_app + route files + register_core
laravel.run(app, bootstrap.options())      // console dispatch or serve $PORT/8080
laravel.base_app(opts Options) &Application
laravel.register_core(mut app, health string)
laravel.health_check(mut ctx)      // '/up' handler
laravel.not_found_handler          // declarative fallback
laravel.default_config() Config
```

Route files are plain functions called directly — never stored as values
(stock 0.5.2 miscompiles stored cross-module `fn (mut &Router, ...)`):

```v
pub fn web(mut r &laravel.Router, cfg &laravel.Config) {
    r.get('/', welcome.show)
}
```

```v
pub interface ServiceProvider {
    register(mut app Application)
    boot(mut app Application)
}
```

## Facades

All take `&Application` — no globals:

```v
laravel.app_router(app) &Router
laravel.app_orm(app) &ORM
laravel.app_cache(app) &Cache
laravel.app_validator(app) &Validator
laravel.app_events(app) &Events
laravel.app_queue(app) &Queue
laravel.app_auth(app) &Auth
```

## Router

```v
pub type HandlerFn    = fn (mut Context) veb.Result
pub type MiddlewareFn = fn (mut Context) (bool, veb.Result)
pub type RouteSet     = fn (mut r &Router, cfg &Config)

pub struct Route {
pub:
    method     string
    path       string
    middleware []string
}

mut r := app.mut_router() &Router     // bootstrap builds it; route files receive it
r.register_middleware(name string, mw MiddlewareFn)
r.use(names []string)                              // global middleware for later routes
r.get(path, handler) / r.post / r.put / r.patch / r.delete
r.get_named(path, handler, name)                   // + put/post/patch/delete_named
r.url_for(name string, params map[string]string) string
r.add(method, path, handler, middleware []string)
r.add_with(method, full_path, handler, middleware []string)
r.group(prefix string, cb fn (mut RouterGroup))
r.resource(path, index, show, store, update, destroy HandlerFn)  // CRUD set, no names
r.fallback(handler HandlerFn)          // unmatched requests (default: 404)
r.dispatch(mut ctx Context) veb.Result
r.routes() []Route
laravel.not_found_handler              // declarative fallback: r.fallback(laravel.not_found_handler)
```

`RouterGroup`: `get / post / put / patch / delete`, `middleware(name)`, nested `group()`.

```v
pub struct Context {
    veb.Context
pub mut:
    app    &Application
    user   string
    params map[string]string
}
ctx.param(name string) string
laravel.new_app(app &Application) App  // veb wrapper; catch-all → dispatch
```

## ORM & Database

```v
mut orm := laravel.new_orm(path string)! ORM  // ':memory:' or file path
orm.exec_raw(sql string)!
orm.create_table[T]()!
orm.save[T](item T)!
orm.all[T]() []T
orm.find[T](id int)! T                        // error 'orm: record not found'

mut db := laravel.new_database() Database
mut db.add(name string, orm ORM)
db.connection(name string)? ORM
db.has(name string) bool
```

Models use `table` + `primary; sql: serial` tags — see [Database](database.md).

## Migrations

```v
laravel.run_migrations(mut orm ORM, dir string)!
laravel.run_rollback(mut orm ORM, dir string)!  // *.down.sql, reverse order
laravel.run_seeds(mut orm ORM, dir string)!     // same runner, seeds dir
```

## Validation

```v
v := laravel.new_validator() Validator
v.validate(data map[string]string, rules map[string]string)! map[string]string
// rules: required | min:n | max:n | email | numeric | in:a,b,c
```

## Cache

```v
mut c := laravel.new_cache() Cache
mut c.put(key, value string, seconds int)  // seconds <= 0 → no expiry
c.get[T](key)? T                           // string | int | bool | f64
c.has(key string) bool
mut c.forget(key string)
mut c.flush()
c.keys() []string
```

## Events

```v
mut e := laravel.new_events() Events
mut e.listen[T](handler fn (&Application, T))
e.dispatch[T](app &Application, event T)
```

## Queues

```v
pub interface Job { handle(mut app Application) }

mut q := laravel.new_queue() Queue
mut q.push(job Job)
mut q.work(mut app Application)  // runs all jobs, then clears

rq := laravel.new_redis_queue() RedisQueue  // host, port, connect()!, is_connected()
sq := laravel.new_sqs_queue() SQSQueue      // region, queue_url
```

## Auth, Sessions & Gates

```v
a := laravel.new_auth() Auth
a.issue_token(user string) string
a.verify_token(token string)? string
a.check_token(token string) bool
a.user_from_token(token string)? string
a.issue_refresh_token(user string) string   // 'refresh.' + token
a.verify_refresh_token(token string)? string
a.refresh(refresh_token string)? string
a.hash_password(password string)! string    // bcrypt
a.check_password(password, hash string) bool
a.login(mut session Session, user string)
a.logout(mut session Session)
a.user(session Session)? string

mut s := laravel.new_session() Session
mut s.put(key, value string)
s.get(key string)? string
mut s.forget(key string)
s.has(key string) bool
s.all() map[string]string
mut s.flush()

mut g := laravel.new_gate() Gate
mut g.define(name string, policy fn (&Application, string) bool)
mut g.policy(name string, cb fn (&Application, string) bool)  // alias
g.allows(app &Application, name, user string) bool
g.deny(app &Application, name, user string) bool
g.authorize(app &Application, name, user string)!              // error when denied
```

## Views & Assets

```v
v := laravel.new_view() View
v.render(name string, data map[string]string) string  // resources/views/<name>

laravel.asset(path string) string
laravel.mix(manifest_path, asset string) string
laravel.vite_asset(entry string) string
laravel.vite_scripts(entry string) string
laravel.vite_hot() string
laravel.vite_dev(entry string) string
```

## Inertia

```v
pub struct InertiaPage {
pub:
    component string
    props     map[string]string
    url       string
    version   string  // '1'
}
laravel.inertia_response(mut ctx Context, component string, props map[string]string, url string) veb.Result
```

## Workflows

```v
mut w := laravel.new_workflow(id string) Workflow  // unsafe ids → 'invalid'
mut w.set(key, value string)   // persists
w.get(key string)? string
w.has(key string) bool
w.keys() []string
mut w.delete(key string)       // persists
w.exists() bool
mut w.reset()                  // persists empty state
mut w.save()
mut w.load()
```

## OpenAPI

```v
laravel.openapi_json(title string, routes []Route) string
```

## WebSockets

```v
mut ws := laravel.new_websocket_server(port int, route string) WebSocketServer
mut ws.on_connect(cb fn (mut websocket.ServerClient)! bool)!
ws.on_message(cb fn (mut websocket.Client, &websocket.Message)!)
ws.on_close(cb fn (mut websocket.Client, int, string)!)
mut ws.set_ping_interval(seconds int)
ws.get_ping_interval() int
mut ws.listen()!
```

## Testing

```v
laravel.test_request(app &Application, method, url, data string)!&Context
laravel.test_request_with_headers(app &Application, method, url, data string, headers map[string]string)!&Context
laravel.assert_status(ctx &Context, expected int)
laravel.assert_see(ctx &Context, substr string)
laravel.assert_json_field(body, field, expected string)
laravel.mock_service[T](mut app Application, service T)
laravel.new_snapshot(dir string) Snapshot
snap.assert_match(name, body string)!
```

## Config & Modules

```v
mut c := laravel.new_config() Config
mut c.set(key, value string)
c.get(key, default_ string) string
c.has(key string) bool
c.all() map[string]string
mut c.load(entries map[string]string)
c.save_cache(path string)!
mut c.load_cache(path string)!
laravel.module_manifests() []ModuleManifest

mut app.remember[T](factory fn (mut Application) T) T
mut app.forget[T]()
mut app.rebind[T](service T)
mut console := laravel.new_console() Console
console.register(cmd ConsoleCommand)
console.has(name string) bool
console.names() []string
mut console.run(mut app, name string, args []string)!
```

## Route Caching

```v
r.to_table() []string
r.save_cache(path string)!int
mut r.load_cache(path string)!int
r.rehydrate(handlers map[string]HandlerFn) int
laravel.route_cache_key(method, path string) string
```

## Validation Extras

```v
// extra built-ins: boolean | url | same:f | different:f | confirmed | regex:pat | nullable
mut reg := laravel.new_rule_registry() RuleRegistry
mut reg.register(name string, rule CustomRule)
reg.validate(data, rules, custom map[string]string)!map[string]string
laravel.flatten_nested(data map[string]map[string]string) map[string]string
v.validate_nested(data, rules)!map[string]string
```

## Cache Stores

```v
mut fc := laravel.new_file_cache(dir string) FileCache
fc.put(key, value string, seconds int)!
fc.get(key string)?string
mut tagged := laravel.new_tagged_cache(mut inner Cache, tag string) TaggedCache
mut lck := laravel.new_cache_lock(mut inner Cache, key string, seconds int) CacheLock
lck.acquire(owner string) bool
lck.release(owner string) bool
```

## Events Bus

```v
mut bus := laravel.new_string_bus() StringBus
bus.listen(name string, handler fn (&Application, string, string))
bus.listen_wildcard(pattern string, handler fn (&Application, string, string))
bus.dispatch(app &Application, name, payload string)
bus.bridge_to_queue(mut queue Queue, name, payload string)
```

## Queue Jobs

```v
mut store := laravel.new_failed_job_store() FailedJobStore
store.record(job_name, err string)
mut batch := laravel.new_job_batch(name string) JobBatch
batch.add(job Job) / batch.dispatch(mut queue) / batch.work_all(mut app)
mut chain := laravel.new_job_chain() JobChain
chain.then(job Job) JobChain / chain.dispatch(mut queue) / chain.run(mut app)
mut limiter := laravel.new_rate_limiter(mut cache Cache) RateLimiter
limiter.hit(key string, max int, window int) bool
```

## Auth Extras

```v
mut pr := laravel.new_password_resets(ttl int) PasswordResets
pr.issue(user string) string / pr.verify(token)?string / pr.consume(token)?string
mut ev := laravel.new_email_verifier(ttl int) EmailVerifier
mut rm := laravel.new_remember_me() RememberMe
```

## ORM Extras

```v
mut s := laravel.new_schema(table string) Schema
s.increments(name) / s.string(name) / s.boolean(name) / s.timestamps() / s.soft_deletes()
s.to_sql() string / s.create(mut orm)!
laravel.paginate[T](items []T, page, per_page int) Paginator[T]
laravel.filter_items[T](items []T, pred fn (T) bool) []T
mut hooks := laravel.new_model_hooks() ModelHooks
hooks.on(table string, event ModelEvent, handler fn (&Application, string))
mut f := laravel.new_factory(table string) Factory
```

## Mail / Filesystem / Notifications / Scheduler

```v
mut mailer := laravel.new_mailer_service(driver MailDriver) MailerService
laravel.new_log_mailer(path string) LogMailer
laravel.new_smtp_mailer(config SmtpConfig, fallback string) SmtpMailer
mut fs := laravel.new_filesystem(root string) Filesystem
fs.put/get/exists/delete/size(name string)
mut s3 := laravel.new_s3_filesystem(config S3Config, local_root string) S3Filesystem
mut db := laravel.new_database_channel() DatabaseChannel
mut notifier := laravel.new_notifier(mut mail MailerService, mut db DatabaseChannel, mut bus StringBus)
notifier.send(mut app, user string, notif Notification)!
mut sched := laravel.new_scheduler() Scheduler
sched.call/every_minute/hourly/daily(name string, task fn (mut Application))
sched.run_due(mut app, force bool) []string
```

## Example Application

| Symbol | Description |
| ------ | ----------- |
| `bootstrap.boot() &Application` | Build app via `laravel.build_app(options())` |
| `bootstrap.migrate()` | Create `tasks` + `posts` tables + print `migrated` |
| `bootstrap.seed()` | Insert sample task/post + print `seeded` |
| `routes.web(mut r, cfg)` | `/`, named `/tasks` set, `/admin/*` group, declarative fallback |
| `controllers.tasks_index / .tasks_store` | List as JSON / validate + save |
| `models.Task{ id, title, completed, user_id }` | `@[table: 'tasks']`, `is_pending()` helper |

Next: [Introduction](index.md) · [Testing](testing.md) · [Artisan CLI](artisan.md)
