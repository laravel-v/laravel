module jobs

import laravel

// SendWelcomeEmail is a queued job, mirroring Laravel Go's plain-struct
// jobs with a `handle` method. Dispatch it from a handler:
//
// ```v
// mut q := ctx.app.make[laravel.Queue]()
// q.push(jobs.SendWelcomeEmail{ email: 'a@x.io' })
// ```
pub struct SendWelcomeEmail {
pub:
	email string
}

pub fn (j SendWelcomeEmail) handle(mut app laravel.Application) {
	mut cache := app.make[laravel.Cache]()
	cache.put('welcome:' + j.email, 'sent', 3600)
}
