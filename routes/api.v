module routes

import laravel
import app.controllers

// api registers the stateless JSON routes under `/api`, mirroring Laravel
// Go's routes/api.go. No session middleware runs here; callers authenticate
// with a Bearer token (see docs/tutorial-api-auth.md).
pub fn api(app &laravel.Application) {
	mut r := app.mut_router()
	r.group('/api', fn (mut g laravel.RouterGroup) {
		g.get('/tasks', controllers.TaskController{}.index)
		g.post('/tasks', controllers.TaskController{}.store)
	})
}
