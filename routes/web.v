module routes

import laravel.v
import app.controllers

pub fn web(app &v.Application) {
	mut r := app.mut_router()
	r.get('/tasks', controllers.TaskController{}.index)
	r.post('/tasks', controllers.TaskController{}.store)
	r.group('/admin', fn (mut g v.RouterGroup) {
		g.middleware('auth')
		g.get('/tasks', controllers.TaskController{}.index)
	})
}
