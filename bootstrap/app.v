module bootstrap

import laravel
import app.models
import app.providers
import routes

pub fn boot() &laravel.Application {
	mut app := laravel.new_application()
	app.register_provider(providers.AppServiceProvider{})
	app.boot()
	routes.web(app)
	app.bind[laravel.Router](*app.mut_router())
	return app
}

pub fn migrate() {
	mut app := boot()
	mut orm := app.make[laravel.ORM]()
	orm.create_table[models.Task]() or { panic(err) }
	println('migrated')
}

pub fn seed() {
	mut app := boot()
	mut orm := app.make[laravel.ORM]()
	orm.save[models.Task](models.Task{ title: 'Sample task' }) or { panic(err) }
	println('seeded')
}
