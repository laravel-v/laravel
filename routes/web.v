module routes

import laravel
import veb
import app.controllers

pub fn web(app &laravel.Application) {
	mut r := app.mut_router()
	r.get('/tasks', controllers.TaskController{}.index)
	r.post('/tasks', controllers.TaskController{}.store)
	r.get('/', fn (mut ctx laravel.Context) veb.Result { return ctx.text('Home') })
	r.group('/admin', fn (mut g laravel.RouterGroup) {
		g.middleware('auth')
		g.get('/tasks', controllers.TaskController{}.index)
	})
}
