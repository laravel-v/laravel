# Queues and Workflows

Queued jobs, durable workflows, events, listeners, and scheduled tasks
(adapted from Laravel Go's `queues-and-workflows` skill).

## Jobs

Plain structs with `handle(mut app)`, implementing `laravel.Job`:

```v
// jobs/send_welcome_email.v
pub struct SendWelcomeEmail {
pub:
    email string
pub mut:
    cache &laravel.Cache = unsafe { nil }
}

pub fn (j SendWelcomeEmail) handle(mut app laravel.Application) {
    _ = app
    j.cache.put('welcome:' + j.email, 'sent', 3600)
}
```

Dispatch sets dependencies explicitly — `handle` never resolves services:

```v
mut q := ctx.queue()
q.push(jobs.SendWelcomeEmail{ email: 'a@x.io', cache: ctx.cache() })
```
Run workers with `v run . queue:work`. Drivers: in-memory executes now;
database/Redis/SQS descriptors exist (`DatabaseQueueDescriptor`,
`redis_queue.v`, `sqs_queue.v`) with in-memory execution — see
`docs/laravel-go-parity.md` for the execution gap.

`JobBatch` / `JobChain` compose jobs; `FailedJobStore` + `RateLimiter`
harden production queues (see `docs/queues.md`).

## Events and Listeners

```v
// events/user_registered.v
pub struct UserRegistered {
pub:
    user_id int
    email   string
}

// listeners/send_welcome_email.v
pub fn register(mut app laravel.Application) {
    mut evts := app.make[laravel.Events]()
    evts.listen[events.UserRegistered](on_user_registered)
}
```

Wire `listeners.register(mut app)` in provider `boot()`. Dispatch with
`evts.dispatch(app, events.UserRegistered{...})`. Wildcard (`trailing-*`)
and `bridge_to_queue` variants live in `events_bus.v`.

## Workflows and Schedule

Durable workflows (`laravel/workflow.v`) checkpoint JSON state to
`storage/workflows/`, surviving deploys and restarts — resume with
`new_workflow(id)` + `load()`. Cron-like tasks go through the `Scheduler`
(`docs/scheduling.md`); console entry points live in `commands/`.
