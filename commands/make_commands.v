module commands

import os
import laravel

pub struct MakeHandlerCommand {}

pub fn (c MakeHandlerCommand) name() string {
	return 'make:handler'
}

pub fn (c MakeHandlerCommand) description() string {
	return 'Create a handler stub in handlers/<name>.'
}

pub fn (c MakeHandlerCommand) handle(mut app laravel.Application, args []string) {
	_ = app
	if args.len < 1 {
		println('usage: make:handler Name')
		return
	}
	name := args[0]
	lower := name.to_lower()
	os.mkdir_all('handlers/${lower}') or {}
	os.write_file('handlers/${lower}/${lower}.v', "module ${lower}\n\nimport veb\nimport laravel\n\npub fn index(mut ctx laravel.Context) veb.Result {\n\treturn ctx.text('${name} index')\n}\n") or {
		panic(err)
	}
	println('created handler ${name}')
}

pub struct MakeModelCommand {}

pub fn (c MakeModelCommand) name() string {
	return 'make:model'
}

pub fn (c MakeModelCommand) description() string {
	return 'Create a model stub in models.'
}

pub fn (c MakeModelCommand) handle(mut app laravel.Application, args []string) {
	_ = app
	if args.len < 1 {
		println('usage: make:model Name')
		return
	}
	name := args[0]
	os.mkdir_all('models') or {}
	os.write_file('models/${name.to_lower()}.v', 'module models\n\npub struct ${name} {\npub mut:\n\tid int\n}\n') or {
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
