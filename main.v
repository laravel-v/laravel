module main

import veb
import laravel
import bootstrap

fn main() {
	app := bootstrap.boot()
	mut veb_app := laravel.new_app(app)
	veb.run_at[laravel.App, laravel.Context](mut veb_app, port: 8080) or { panic(err) }
}
