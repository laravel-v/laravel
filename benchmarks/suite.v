module main

import laravel
import time
import veb

fn bench(name string, n int, f fn ()) {
	start := time.now()
	for _ in 0 .. n {
		f()
	}
	dur := time.since(start)
	ops := f64(n) / dur.seconds()
	println('${name}: ${n} ops in ${dur} = ${ops:.2f} ops/s')
}

fn main() {
	// Router: exact-match dispatch without network listener.
	app := laravel.new_application()
	mut r := app.mut_router()
	r.get('/ping', fn (mut ctx laravel.Context) veb.Result {
		return ctx.text('pong')
	})
	bench('router.dispatch exact', 20000, fn [app] () {
		_ = laravel.test_request(app, 'GET', '/ping', '') or { return }
	})

	// Container make.
	mut app2 := laravel.new_application()
	app2.bind[laravel.Cache](laravel.new_cache())
	bench('container.make', 200000, fn [app2] () {
		_ = app2.make[laravel.Cache]()
	})

	// Validation.
	v := laravel.new_validator()
	data := {
		'email': 'a@example.com'
		'name':  'Amina'
	}
	rules := {
		'email': 'required|email'
		'name':  'required|min:3|max:50'
	}
	bench('validation', 50000, fn [v, data, rules] () {
		_ = v.validate(data, rules) or { return }
	})

	// ORM raw insert on :memory:.
	mut orm := laravel.new_orm(':memory:') or { panic(err) }
	orm.exec_raw('CREATE TABLE IF NOT EXISTS bench_items (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT)') or {
		panic(err)
	}
	bench('orm.exec_raw insert', 2000, fn [mut orm] () {
		orm.exec_raw("INSERT INTO bench_items (title) VALUES ('x')") or { return }
	})
}
