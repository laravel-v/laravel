module commands

import laravel
import app.providers
import routes

// boot_app composes the application: providers, boot, routes. It is the
// single composition root used by `laravel.Run` commands and by
// `bootstrap.Options()`-based boot alike, so CLI and HTTP always share one
// wiring. (Only `commands/` and `bootstrap/` compose providers; nothing else
// may, which keeps the dependency direction acyclic.)
pub fn boot_app() &laravel.Application {
	mut app := laravel.new_application()
	app.register_provider(providers.AppServiceProvider{})
	app.boot()
	routes.web(app)
	routes.api(app)
	routes.channels(app)
	mut router := app.mut_router()
	router.get('/up', laravel.health_check)
	app.bind[laravel.Router](*app.mut_router())
	return app
}

// all returns every artisan-style command, mirroring Laravel Go's
// `commands.All`. `serve` is intentionally absent: it is a `Run` built-in.
pub fn all() []laravel.ConsoleCommand {
	mut out := []laravel.ConsoleCommand{}
	out << MigrateCommand{}
	out << SeedCommand{}
	out << QueueWorkCommand{}
	out << RouteListCommand{}
	out << RouteCacheCommand{}
	out << RouteClearCommand{}
	out << ConfigCacheCommand{}
	out << ConfigClearCommand{}
	out << MakeControllerCommand{}
	out << MakeModelCommand{}
	out << MakeSeederCommand{}
	out << McpCommand{}
	out << NewCommand{}
	return out
}
