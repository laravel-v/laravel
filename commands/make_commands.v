module commands

import os
import laravel

pub struct MakeControllerCommand {}

pub fn (c MakeControllerCommand) name() string {
	return 'make:controller'
}

pub fn (c MakeControllerCommand) description() string {
	return 'Create a controller stub in app/controllers.'
}

pub fn (c MakeControllerCommand) handle(mut app laravel.Application, args []string) {
	_ = app
	if args.len < 1 {
		println('usage: make:controller Name')
		return
	}
	name := args[0]
	os.mkdir_all('app/controllers') or {}
	os.write_file('app/controllers/${name.to_lower()}_controller.v', 'module controllers\n\nimport laravel\n\npub struct ${name}Controller {}\n') or {
		panic(err)
	}
	println('created controller ${name}')
}

pub struct MakeModelCommand {}

pub fn (c MakeModelCommand) name() string {
	return 'make:model'
}

pub fn (c MakeModelCommand) description() string {
	return 'Create a model stub in app/models.'
}

pub fn (c MakeModelCommand) handle(mut app laravel.Application, args []string) {
	_ = app
	if args.len < 1 {
		println('usage: make:model Name')
		return
	}
	name := args[0]
	os.mkdir_all('app/models') or {}
	os.write_file('app/models/${name.to_lower()}.v', 'module models\n\npub struct ${name} {\npub mut:\n\tid int\n}\n') or {
		panic(err)
	}
	println('created model ${name}')
}

pub struct MakeSeederCommand {}

pub fn (c MakeSeederCommand) name() string {
	return 'make:seeder'
}

pub fn (c MakeSeederCommand) description() string {
	return 'Create a seeder stub in database/seeders.'
}

pub fn (c MakeSeederCommand) handle(mut app laravel.Application, args []string) {
	_ = app
	if args.len < 1 {
		println('usage: make:seeder Name')
		return
	}
	name := args[0]
	os.mkdir_all('database/seeders') or {}
	stub := 'module seeders\n\nimport laravel\n\n// seed_${name.to_lower()} inserts starter ${name} records.\n'
	os.write_file('database/seeders/${name.to_lower()}_seeder.v', stub) or {
		panic(err)
	}
	println('created seeder ${name}')
}
