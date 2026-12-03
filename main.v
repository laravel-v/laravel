module main

import x.json2
import os
import veb
import mcp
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
			'serve' {
				port := if args.len > 1 { args[1].int() } else { 8080 }
				app := bootstrap.boot()
				mut veb_app := laravel.new_app(app)
				veb.run_at[laravel.App, laravel.Context](mut veb_app, port: port) or {
					panic(err)
				}
				return
			}
			'route:list' {
				app := bootstrap.boot()
				for row in app.mut_router().to_table() {
					println(row)
				}
				return
			}
			'route:cache' {
				app := bootstrap.boot()
				os.mkdir_all('storage') or {}
				n := app.mut_router().save_cache('storage/routes.cache') or {
					panic(err)
				}
				println('cached ${n} routes')
				return
			}
			'route:clear' {
				os.rm('storage/routes.cache') or {}
				println('route cache cleared')
				return
			}
			'config:cache' {
				mut config := laravel.new_config()
				config.load({
					'app.name':  'Laravel V'
					'app.env':   'production'
					'cache.dir': 'storage/cache'
				})
				os.mkdir_all('storage') or {}
				config.save_cache('storage/config.cache') or { panic(err) }
				println('configuration cached')
				return
			}
			'config:clear' {
				os.rm('storage/config.cache') or {}
				println('configuration cache cleared')
				return
			}
			'make:seeder' {
				if args.len < 2 {
					println('usage: make:seeder Name')
					return
				}
				name := args[1]
				os.mkdir_all('database/seeds') or {}
				os.write_file('database/seeds/${name.to_lower()}.sql', '-- seed: ${name}\n') or {
					panic(err)
				}
				println('created seeder ${name}')
				return
			}
			'mcp' {
				run_mcp()
				return
			}
			'new' {
				if args.len < 2 {
					println('usage: new Name')
					return
				}
				new_project(args[1]) or { panic(err) }
				return
			}
			else {}
		}
	}

	app := bootstrap.boot()
	mut veb_app := laravel.new_app(app)
	veb.run_at[laravel.App, laravel.Context](mut veb_app, port: 8080) or { panic(err) }
}

fn run_mcp() {
	mut server := mcp.new_server(mcp.ServerConfig{
		name:         'laravel-v'
		version:      '0.1.0'
		instructions: 'Laravel V artisan MCP server for agents.'
	})

	server.add_tool(mcp.Tool{
		name:        'migrate'
		description: 'Run database migrations.'
	}, fn (ctx mcp.Context, arguments string) !mcp.ToolResult {
		bootstrap.migrate()
		return mcp.ToolResult{ content: mcp.text_content('migrated') }
	}) or { panic(err) }

	server.add_tool(mcp.Tool{
		name:        'seed'
		description: 'Seed the database.'
	}, fn (ctx mcp.Context, arguments string) !mcp.ToolResult {
		bootstrap.seed()
		return mcp.ToolResult{ content: mcp.text_content('seeded') }
	}) or { panic(err) }

	server.add_tool(mcp.Tool{
		name:         'make_controller'
		description:  'Create a controller stub. Arguments: {"name":"Name"}'
		input_schema: '{"type":"object","properties":{"name":{"type":"string"}},"required":["name"]}'
	}, fn (ctx mcp.Context, arguments string) !mcp.ToolResult {
		args := json2.decode[map[string]string](arguments, json2.DecoderOptions{}) or { map[string]string{} }
		name := args['name'] or { return error('name is required') }
		os.mkdir_all('app/controllers') or {}
		os.write_file('app/controllers/${name.to_lower()}_controller.v', 'module controllers\n\nimport laravel\n\npub struct ${name}Controller {}\n') or { return error(err.msg()) }
		return mcp.ToolResult{ content: mcp.text_content('created controller ${name}') }
	}) or { panic(err) }

	server.add_tool(mcp.Tool{
		name:         'make_model'
		description:  'Create a model stub. Arguments: {"name":"Name"}'
		input_schema: '{"type":"object","properties":{"name":{"type":"string"}},"required":["name"]}'
	}, fn (ctx mcp.Context, arguments string) !mcp.ToolResult {
		args := json2.decode[map[string]string](arguments, json2.DecoderOptions{}) or { map[string]string{} }
		name := args['name'] or { return error('name is required') }
		os.mkdir_all('app/models') or {}
		os.write_file('app/models/${name.to_lower()}.v', 'module models\n\npub struct ${name} {\npub mut:\n\tid int\n}\n') or { return error(err.msg()) }
		return mcp.ToolResult{ content: mcp.text_content('created model ${name}') }
	}) or { panic(err) }

	server.add_tool(mcp.Tool{
		name:        'queue_work'
		description: 'Process queued jobs.'
	}, fn (ctx mcp.Context, arguments string) !mcp.ToolResult {
		mut app := bootstrap.boot()
		mut queue := app.make[laravel.Queue]()
		queue.work(mut app)
		return mcp.ToolResult{ content: mcp.text_content('queue processed') }
	}) or { panic(err) }

	server.add_tool(mcp.Tool{
		name:        'route_list'
		description: 'List registered routes.'
	}, fn (ctx mcp.Context, arguments string) !mcp.ToolResult {
		app := bootstrap.boot()
		mut out := ''
		for route in app.mut_router().routes() {
			out += '${route.method} ${route.path}\n'
		}
		return mcp.ToolResult{ content: mcp.text_content(out) }
	}) or { panic(err) }

	server.add_tool(mcp.Tool{
		name:        'app_info'
		description: 'Show application info.'
	}, fn (ctx mcp.Context, arguments string) !mcp.ToolResult {
		return mcp.ToolResult{ content: mcp.text_content('Laravel V 0.1.0') }
	}) or { panic(err) }

	server.add_tool(mcp.Tool{
		name:        'model_list'
		description: 'List model files.'
	}, fn (ctx mcp.Context, arguments string) !mcp.ToolResult {
		files := os.ls('app/models') or { []string{} }
		return mcp.ToolResult{ content: mcp.text_content(files.join('\n')) }
	}) or { panic(err) }

	server.add_tool(mcp.Tool{
		name:        'controller_list'
		description: 'List controller files.'
	}, fn (ctx mcp.Context, arguments string) !mcp.ToolResult {
		files := os.ls('app/controllers') or { []string{} }
		return mcp.ToolResult{ content: mcp.text_content(files.join('\n')) }
	}) or { panic(err) }

	server.add_tool(mcp.Tool{
		name:        'view_list'
		description: 'List view files.'
	}, fn (ctx mcp.Context, arguments string) !mcp.ToolResult {
		files := os.ls('resources/views') or { []string{} }
		return mcp.ToolResult{ content: mcp.text_content(files.join('\n')) }
	}) or { panic(err) }

	server.add_tool(mcp.Tool{
		name:        'workflow_list'
		description: 'List workflow files.'
	}, fn (ctx mcp.Context, arguments string) !mcp.ToolResult {
		files := os.ls('storage/workflows') or { []string{} }
		return mcp.ToolResult{ content: mcp.text_content(files.join('\n')) }
	}) or { panic(err) }

	server.add_tool(mcp.Tool{
		name:        'queue_status'
		description: 'Show queue status.'
	}, fn (ctx mcp.Context, arguments string) !mcp.ToolResult {
		app := bootstrap.boot()
		q := app.make[laravel.Queue]()
		return mcp.ToolResult{ content: mcp.text_content('jobs: ${q.jobs.len}') }
	}) or { panic(err) }

	server.serve_stdio() or { panic(err) }
}

fn new_project(name string) ! {
	if name.contains('..') || name.contains('/') || name.contains('\\') {
		return error('invalid project name')
	}
	entries := os.ls('.') or { return err }
	os.mkdir_all(name) or { return err }
	for entry in entries {
		if entry == name || entry in ['.git', '.v-cache', '.vmodules', 'site', 'storage', 'resources'] {
			continue
		}
		if entry.ends_with('.exe') || entry.ends_with('.manifest') {
			continue
		}
		src := './${entry}'
		dst := '${name}/${entry}'
		if os.is_dir(src) {
			copy_tree(src, dst) or { return err }
		} else {
			os.cp(src, dst, os.CopyParams{}) or { return err }
		}
	}
	vmod := os.read_file('${name}/v.mod') or { '' }
	os.write_file('${name}/v.mod', vmod.replace("name: 'laravel_v'", "name: '${name}'")) or { return err }
	println('created project ${name}')
	println('next: cd ${name} && v test tests/ && v run .')
}

fn copy_tree(src string, dst string) ! {
	entries := os.ls(src) or { return err }
	os.mkdir_all(dst) or { return err }
	for entry in entries {
		if entry in ['.git', '.v-cache', '.vmodules', 'site', 'storage', 'resources'] {
			continue
		}
		if entry.ends_with('.exe') || entry.ends_with('.manifest') {
			continue
		}
		s := '${src}/${entry}'
		d := '${dst}/${entry}'
		if os.is_dir(s) {
			copy_tree(s, d) or { return err }
		} else {
			os.cp(s, d, os.CopyParams{}) or { return err }
		}
	}
}
