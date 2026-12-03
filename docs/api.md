# API Reference

Every public symbol in module `laravel`, plus the example application surface. For guides, start with [Architecture](architecture.md); this page is the lookup table.

## Application & Container

```v
app := laravel.new_application() &Application
app.bind[T](service T)
svc := app.make[T]() T        // panics when unbound: 'service not bound: ...'
app.has[T]() bool
mut r := app.mut_router() &Router
mut app.register_provider(p ServiceProvider)
mut app.boot()                // calls boot() on providers in order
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
laravel.app_router(app) Router
laravel.app_orm(app) ORM
laravel.app_cache(app) Cache
laravel.app_validator(app) Validator
laravel.app_events(app) Events
laravel.app_queue(app) Queue
laravel.app_auth(app) Auth
```

## Router

```v
pub type HandlerFn    = fn (mut Context) veb.Result
pub type MiddlewareFn = fn (mut Context) (bool, veb.Result)

pub struct Route {
pub:
    method     string
    path       string
    middleware []string
}

mut r := laravel.new_router(app)
r.register_middleware(name string, mw MiddlewareFn)
r.use(names []string)                              // global middleware for later routes
r.get(path, handler) / r.post / r.put / r.patch / r.delete
r.add(method, path, handler, middleware []string)
r.add_with(method, full_path, handler, middleware []string)
r.group(prefix string, cb fn (mut RouterGroup))
r.dispatch(mut ctx Context) veb.Result
r.routes() []Route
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
laravel.test_request(app &Application, method, url, data string)!&veb.Context
```

## Example Application

| Symbol | Description |
| ------ | ----------- |
| `bootstrap.boot() &Application` | Create app, register provider, boot, register routes |
| `bootstrap.migrate()` | Create `tasks` table + print `migrated` |
| `bootstrap.seed()` | Insert sample task + print `seeded` |
| `routes.web(app)` | `/`, `/tasks` (GET/POST), `/admin/*` group |
| `controllers.TaskController{}.index / .store` | List as JSON / validate + save |
| `models.Task{ id, title, completed, user_id }` | `@[table: 'tasks']`, `is_pending()` helper |

Next: [Introduction](index.md) · [Testing](testing.md) · [Artisan CLI](artisan.md)
