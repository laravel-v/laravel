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

pub fn (c TaskController) show(mut ctx laravel.Context) veb.Result {
	id := ctx.param('id').int()
	task := ctx.app.make[laravel.ORM]().find[models.Task](id) or {
		return ctx.not_found()
	}
	return ctx.json(task)
}

pub fn (c TaskController) update(mut ctx laravel.Context) veb.Result {
	id := ctx.param('id').int()
	orm := ctx.app.make[laravel.ORM]()
	orm.find[models.Task](id) or {
		return ctx.not_found()
	}
	validator := ctx.app.make[laravel.Validator]()
	data := validator.validate({
		'title': ctx.req.data
	}, {
		'title': 'required|max:255'
	}) or {
		return ctx.text(err.msg())
	}
	title := (data['title'] or { '' }).replace("'", "''")
	orm.exec_raw("update tasks set title = '${title}' where id = ${id}") or {
		return ctx.server_error(err.msg())
	}
	updated := orm.find[models.Task](id) or {
		return ctx.server_error(err.msg())
	}
	return ctx.json(updated)
}

pub fn (c TaskController) destroy(mut ctx laravel.Context) veb.Result {
	id := ctx.param('id').int()
	orm := ctx.app.make[laravel.ORM]()
	orm.find[models.Task](id) or {
		return ctx.not_found()
	}
	orm.exec_raw('delete from tasks where id = ${id}') or {
		return ctx.server_error(err.msg())
	}
	return ctx.text('deleted')
}
