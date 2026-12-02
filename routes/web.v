module routes

import laravel
import app.controllers

pub fn web(app &laravel.Application) {
	mut r := app.mut_router()
	r.get('/tasks', controllers.TaskController{}.index)
	r.post('/tasks', controllers.TaskController{}.store)
	r.group('/admin', fn (mut g laravel.RouterGroup) {
		g.middleware('auth')
		g.get('/tasks', controllers.TaskController{}.index)
	})
}
