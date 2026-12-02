module main

import veb
import laravel.v
import bootstrap

fn main() {
	app := bootstrap.boot()
	mut veb_app := v.new_app(app)
	veb.run_at[v.App, v.Context](mut veb_app, port: 8080) or { panic(err) }
}
