module routes

import laravel
import app.controllers
import handlers.welcome

// web registers the browser routes (session, CSRF), mirroring Laravel Go's
// routes/web.go. The router and config arrive as explicit parameters —
// constructed once in `bootstrap.options()` / `commands.boot_app` — so
// this file only declares routes and never touches the container.
pub fn web(mut r &laravel.Router, cfg &laravel.Config) {
	_ = cfg
	r.get('/', welcome.show)
	r.get_named('/tasks', controllers.tasks_index, 'tasks.index')
	r.get_named('/tasks/:id', controllers.tasks_show, 'tasks.show')
	r.post('/tasks', controllers.tasks_store)
	r.put('/tasks/:id', controllers.tasks_update)
	r.patch('/tasks/:id', controllers.tasks_update)
	r.delete('/tasks/:id', controllers.tasks_destroy)
	r.group('/admin', fn (mut g laravel.RouterGroup) {
		g.middleware('auth')
		g.get('/tasks', controllers.tasks_index)
	})
	r.fallback(laravel.not_found_handler)
}
