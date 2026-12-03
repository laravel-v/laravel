module bootstrap

import laravel
import app.providers
import commands
import routes
import database.migrations
import database.seeders

// options wires the application explicitly — routes, middleware drivers,
// database, schedule, listeners, jobs, commands, and services — mirroring
// Laravel Go's `bootstrap.Options()`. There are no globals: `laravel.run`
// consumes exactly this value.
//
// ```v
// // main.v
// import laravel
// import bootstrap
//
// fn main() {
// 	laravel.run(bootstrap.options())
// }
// ```
pub fn options() laravel.Options {
	mut providers_list := []laravel.ServiceProvider{}
	providers_list << providers.AppServiceProvider{}
	return laravel.Options{
		routes:    laravel.Routes{
			web:      routes.web
			api:      routes.api
			channels: routes.channels
			health:   '/up'
		}
		providers: providers_list
		commands:  commands.all()
	}
}

// boot builds a fully wired application for tests and the console. It shares
// the composition root with `options()` (`commands.boot_app`) so HTTP,
// console, and tests can never drift apart.
pub fn boot() &laravel.Application {
	return commands.boot_app()
}

// migrate runs the compiled-in migrations (see database/migrations/).
pub fn migrate() {
	mut app := boot()
	mut orm := app.make[laravel.ORM]()
	migrations.run_all(mut orm) or { panic(err) }
	println('migrated')
}

// seed inserts starter records (see database/seeders/).
pub fn seed() {
	mut app := boot()
	mut orm := app.make[laravel.ORM]()
	seeders.run_all(mut orm) or { panic(err) }
	println('seeded')
}
