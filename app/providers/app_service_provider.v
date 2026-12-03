module providers

import veb
import laravel
import app.models
import listeners

pub struct AppServiceProvider {}

pub fn (p AppServiceProvider) register(mut app laravel.Application) {
	mut orm := laravel.new_orm(':memory:') or { panic(err) }
	orm.create_table[models.Task]() or { panic(err) }

	app.bind[laravel.ORM](orm)
	mut veb_app := laravel.new_app(app)
	app.bind[laravel.Cache](laravel.new_cache())
	app.bind[laravel.Validator](laravel.new_validator())
	app.bind[laravel.Events](laravel.new_events())
	app.bind[laravel.Queue](laravel.new_queue())
	app.bind[laravel.Auth](laravel.new_auth())
	_ = veb_app
}

pub fn (p AppServiceProvider) boot(mut app laravel.Application) {
	mut router := app.mut_router()
	router.register_middleware('auth', auth_middleware)
	listeners.register(mut app)
}

fn auth_middleware(mut ctx laravel.Context) (bool, veb.Result) {
	mut token := ctx.get_custom_header('Authorization') or { '' }
	if token.starts_with('Bearer ') {
		token = token.all_after('Bearer ')
	}
	auth := ctx.app.make[laravel.Auth]()
	user := auth.verify_token(token) or {
		return false, ctx.text('Unauthorized')
	}
	ctx.user = user
	return true, veb.no_result()
}
