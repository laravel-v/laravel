module routes

import veb
import laravel
import app.controllers
import handlers.welcome

// web registers the browser routes (session, CSRF), mirroring Laravel Go's
// routes/web.go. Stateless JSON endpoints live in api.v.
pub fn web(app &laravel.Application) {
	mut r := app.mut_router()
	r.get('/', welcome.show)
	c := controllers.TaskController{}
	r.resource('/tasks', c.index, c.show, c.store, c.update, c.destroy)
	r.group('/admin', fn (mut g laravel.RouterGroup) {
		g.middleware('auth')
		g.get('/tasks', controllers.TaskController{}.index)
	})
	r.fallback(fn (mut ctx laravel.Context) veb.Result {
		return ctx.not_found()
	})
}
