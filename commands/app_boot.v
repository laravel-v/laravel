module commands

import laravel
import app.providers
import routes
import listeners

// boot_app composes the application for console commands: providers, config,
// middleware, route files (direct calls — never stored function values, see
// the note on `laravel.Options`), core routes, listeners. It mirrors
// `bootstrap.boot()` step for step so CLI and HTTP always share one wiring.
// (Only `commands/` and `bootstrap/` compose providers; nothing else may,
// which keeps the dependency direction acyclic.)
pub fn boot_app() &laravel.Application {
	mut providers_list := []laravel.ServiceProvider{}
	providers_list << providers.AppServiceProvider{}
	mut app := laravel.base_app(laravel.Options{
		providers:  providers_list
		middleware: providers.middleware_defs()
	})
	mut cfg := app.make[laravel.Config]()
	mut r := app.mut_router()
	routes.web(mut r, cfg)
	routes.api(mut r, cfg)
	routes.channels(mut r, cfg)
	laravel.register_core(mut app, '/up')
	listeners.register(mut app)
	return app
}

// all returns every artisan-style command, mirroring Laravel Go's
// `commands.All`. `serve` is intentionally absent: it is a `run` built-in.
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
