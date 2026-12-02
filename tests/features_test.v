module main

import os
import laravel

fn test_auth_token() {
	a := laravel.new_auth()
	token := a.issue_token('user1')
	assert a.verify_token(token) or { '' } == 'user1'
}

fn test_workflow() {
	mut w := laravel.new_workflow('demo')
	w.set('status', 'done')
	mut w2 := laravel.new_workflow('demo')
	w2.load()
	assert w2.get('status') or { '' } == 'done'
}

fn test_view() {
	os.mkdir_all('resources/views') or {}
	os.write_file('resources/views/hello.html', 'Hello {{ name }}') or {}
	v := laravel.new_view()
	assert v.render('hello.html', {'name': 'V'}) == 'Hello V'
}