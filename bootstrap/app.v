module bootstrap

import laravel
import app.providers
import routes

pub fn boot() &laravel.Application {
	app := laravel.new_application()
	app.register_provider(providers.AppServiceProvider{})
	app.boot()
	routes.web(app)
	return app
}
