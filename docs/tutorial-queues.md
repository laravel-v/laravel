# Tutorial: Background Jobs & Queues

Dispatch, batch, chain, recover, and schedule background work.

## 1. Define a Job

```v
struct WelcomeEmail {
    user_id int
}

fn (j WelcomeEmail) handle(mut app laravel.Application) {
    // send via MailerService
}
```

## 2. Dispatch & Work

```v
mut q := app.make[laravel.Queue]()
q.push(WelcomeEmail{ user_id: 1 })
q.work(mut app)
```

```sh
v run . queue:work
```

## 3. Batches & Chains

```v
mut batch := laravel.new_job_batch('onboarding')
batch.add(WelcomeEmail{ user_id: 1 })
batch.dispatch(mut queue)
batch.work_all(mut app)

mut chain := laravel.new_job_chain()
chain = chain.then(WelcomeEmail{ user_id: 1 })
chain.run(mut app) // sequential, order preserved
```

## 4. Failed Jobs

```v
mut failed := laravel.new_failed_job_store()
failed.record('WelcomeEmail', 'smtp timeout')
failed.count() // 1 — inspect, alert, retry
```

## 5. Rate Limit & Schedule

```v
mut limiter := laravel.new_rate_limiter(mut cache)
if limiter.hit('user:1', 10, 60) {
    queue.push(WelcomeEmail{ user_id: 1 })
}

sched.hourly('queue-retry', fn (mut app laravel.Application) {
    mut q := app.make[laravel.Queue]()
    q.work(mut app)
})
sched.run_due(mut app, false)
```

Durable state between restarts lives in [Workflows](workflows.md); observability rows go to `DatabaseQueueDescriptor`.

Next: [Queues](queues.md) · [Scheduling](scheduling.md)
