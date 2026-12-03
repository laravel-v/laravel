module main

import os
import veb
import laravel
import bootstrap

fn main() {
	args := if os.args.len > 1 { os.args[1..] } else { []string{} }

	if args.len > 0 {
		match args[0] {
			'migrate' {
				bootstrap.migrate()
				return
			}
			'seed' {
				bootstrap.seed()
				return
			}
			'make:controller' {
				if args.len < 2 {
					println('usage: make:controller Name')
					return
				}
				name := args[1]
				os.mkdir_all('app/controllers') or {}
				os.write_file('app/controllers/${name.to_lower()}_controller.v', 'module controllers\n\nimport laravel\n\npub struct ${name}Controller {}\n') or { panic(err) }
				println('created controller ${name}')
				return
			}
			'make:model' {
				if args.len < 2 {
					println('usage: make:model Name')
					return
				}
				name := args[1]
				os.mkdir_all('app/models') or {}
				os.write_file('app/models/${name.to_lower()}.v', 'module models\n\npub struct ${name} {\npub mut:\n\tid int\n}\n') or { panic(err) }
				println('created model ${name}')
				return
			}
			'queue:work' {
				mut app := bootstrap.boot()
				mut queue := app.make[laravel.Queue]()
				queue.work(mut app)
				println('queue processed')
				return
			}
			else {}
		}
	}

	app := bootstrap.boot()
	mut veb_app := laravel.new_app(app)
	veb.run_at[laravel.App, laravel.Context](mut veb_app, port: 8080) or { panic(err) }
}
