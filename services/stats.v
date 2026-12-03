module services

import laravel
import app.models

// StatsService is an application service: a plain struct built in one place
// and used directly — no container magic. Build it with `services.new(app)`,
// mirroring Laravel Go's `services.New` / `services.From`.
pub struct StatsService {
	app &laravel.Application
}

pub fn new(app &laravel.Application) StatsService {
	return StatsService{
		app: app
	}
}

// task_count returns the number of tasks.
pub fn (s StatsService) task_count() int {
	return s.app.make[laravel.ORM]().all[models.Task]().len
}

// post_count returns the number of posts.
// post_count returns the number of posts (via count: see ORM docs on why
// the second model avoids generic `all[T]` on stock 0.5.2).
pub fn (s StatsService) post_count() int {
	return s.app.make[laravel.ORM]().count('posts')
}
