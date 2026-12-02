module bootstrap

import laravel.v
import app.providers
import routes

pub fn boot() &v.Application {
	app := v.new_application()
	app.register_provider(providers.AppServiceProvider{})
	app.boot()
	routes.web(app)
	return app
}
