module controllers

import veb
import laravel
import app.models

// Task handlers are plain module functions — no controller struct, no
// instantiation in route files. Each takes the request context and returns
// a result, exactly like Laravel Go's handler functions:
//
// ```v
// r.get_named('/tasks', controllers.tasks_index, 'tasks.index')
// ```
//
// Handler signatures are compile-time checked: anything that is not
// `fn (mut laravel.Context) veb.Result` fails the build at the route line.

pub fn tasks_index(mut ctx laravel.Context) veb.Result {
	tasks := ctx.app.make[laravel.ORM]().all[models.Task]()
	return ctx.json(tasks)
}

pub fn tasks_store(mut ctx laravel.Context) veb.Result {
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

pub fn tasks_show(mut ctx laravel.Context) veb.Result {
	id := ctx.param('id').int()
	task := ctx.app.make[laravel.ORM]().find[models.Task](id) or {
		return ctx.not_found()
	}
	return ctx.json(task)
}

pub fn tasks_update(mut ctx laravel.Context) veb.Result {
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

pub fn tasks_destroy(mut ctx laravel.Context) veb.Result {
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
