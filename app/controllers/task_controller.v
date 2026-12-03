module controllers

import veb
import laravel
import app.models

pub struct TaskController {}

pub fn (c TaskController) index(mut ctx laravel.Context) veb.Result {
	tasks := ctx.app.make[laravel.ORM]().all[models.Task]()
	return ctx.json(tasks)
}

pub fn (c TaskController) store(mut ctx laravel.Context) veb.Result {
	validator := ctx.app.make[laravel.Validator]()
	if ctx.req.data.len > 255 {
		return ctx.text('payload too large')
	}
	data := validator.validate({
		'title': ctx.req.data
	}, {
		'title': 'required|max:255'
	}) or {
		return ctx.text(err.msg())
	}
	task := models.Task{
		title: data['title'] or { '' }
	}
	mut orm := ctx.app.make[laravel.ORM]()
	orm.save[models.Task](task) or {
		return ctx.server_error(err.msg())
	}
	return ctx.json(task)
}
