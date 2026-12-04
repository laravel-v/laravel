module providers

import veb
import laravel
import app.models

pub struct AppServiceProvider {}

// register binds every service the routes, handlers, jobs, and listeners
// need. Binding is declaration-only: no requests run here.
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

// boot runs after every provider has registered. Middleware and listeners
// are wired explicitly in `bootstrap.options()` / `bootstrap.boot()` —
// not here — so the full request pipeline is visible in one place.
pub fn (p AppServiceProvider) boot(mut app laravel.Application) {
	_ = app
}

// middleware_defs lists this app's middleware for `Options.middleware`.
// Services needed by middleware are passed explicitly at construction;
// the function values are stored, never resolved from a container.
pub fn middleware_defs() []laravel.MiddlewareDef {
	mut out := []laravel.MiddlewareDef{}
	out << laravel.MiddlewareDef{
		name: 'auth'
		mw:   auth_middleware
	}
	return out
}

pub fn auth_middleware(mut ctx laravel.Context) (bool, veb.Result) {
	mut token := ctx.get_custom_header('Authorization') or { '' }
	if token.starts_with('Bearer ') {
		token = token.all_after('Bearer ')
	}
	auth := ctx.auth()
	user := auth.verify_token(token) or {
		return false, ctx.text('Unauthorized')
	}
	ctx.user = user
	return true, veb.no_result()
}
