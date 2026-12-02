module providers

import veb
import laravel.v
import app.models

pub struct AppServiceProvider {}

pub fn (p AppServiceProvider) register(mut app v.Application) {
	mut orm := v.new_orm(':memory:') or { panic(err) }
	orm.create_table[models.Task]() or { panic(err) }

	app.bind[v.ORM](orm)
	mut veb_app := v.new_app(app)
	app.bind[v.Cache](v.new_cache())
	app.bind[v.Validator](v.new_validator())
	app.bind[v.Events](v.new_events())
	app.bind[v.Queue](v.new_queue())
	app.bind[v.Auth](v.new_auth())
	_ = veb_app
}

pub fn (p AppServiceProvider) boot(mut app v.Application) {
	mut router := app.mut_router()
	router.register_middleware('auth', auth_middleware)
}

fn auth_middleware(mut ctx v.Context) (bool, veb.Result) {
	token := ctx.get_custom_header('Authorization') or { '' }
	if token == '' {
		return false, ctx.text('Unauthorized')
	}
	return true, veb.no_result()
}
