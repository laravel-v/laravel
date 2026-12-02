module main

import veb
import net.http
import laravel
import bootstrap

fn test_http_index() {
	app := bootstrap.boot()
	mut veb_app := laravel.new_app(app)
	ctx := veb.render_request[laravel.App, laravel.Context](mut veb_app, http.Request{
		method: .get
		url:    '/tasks'
	}) or { panic(err) }
	assert ctx.res.body == '[]'
}

fn test_http_store_and_list() {
	app := bootstrap.boot()
	mut veb_app := laravel.new_app(app)
	ctx := veb.render_request[laravel.App, laravel.Context](mut veb_app, http.Request{
		method: .post
		url:    '/tasks'
		data:   'hello'
	}) or { panic(err) }
	assert ctx.res.body.contains('hello')

	ctx2 := veb.render_request[laravel.App, laravel.Context](mut veb_app, http.Request{
		method: .get
		url:    '/tasks'
	}) or { panic(err) }
	assert ctx2.res.body.contains('hello')
}

fn test_http_admin_requires_auth() {
	app := bootstrap.boot()
	mut veb_app := laravel.new_app(app)
	ctx := veb.render_request[laravel.App, laravel.Context](mut veb_app, http.Request{
		method: .get
		url:    '/admin/tasks'
	}) or { panic(err) }
	assert ctx.res.body == 'Unauthorized'
}
