module controllers

import veb
import laravel.v
import app.models

pub struct TaskController {}

pub fn (c TaskController) index(mut ctx v.Context) veb.Result {
	tasks := ctx.app.make[v.ORM]().all[models.Task]()
	return ctx.json(tasks)
}

pub fn (c TaskController) store(mut ctx v.Context) veb.Result {
	validator := ctx.app.make[v.Validator]()
	data := validator.validate({
		'title': ctx.req.data
	}, {
		'title': 'required'
	}) or {
		return ctx.text(err.msg())
	}
	task := models.Task{
		title: data['title'] or { '' }
	}
	mut orm := ctx.app.make[v.ORM]()
	orm.save[models.Task](task) or {
		return ctx.server_error(err.msg())
	}
	return ctx.json(task)
}
