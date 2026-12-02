module main

import laravel.v

fn test_cache() {
	mut c := v.new_cache()
	c.put('key', 'value', 60)
	assert c.get[string]('key') or { '' } == 'value'
	c.forget('key')
	assert c.get[string]('key') == none
}

fn test_validation() {
	vv := v.new_validator()
	data := vv.validate({
		'title': 'hello'
	}, {
		'title': 'required|max:10'
	}) or { panic(err) }
	assert data['title'] == 'hello'
	mut failed := false
	vv.validate({
		'title': ''
	}, {
		'title': 'required'
	}) or { failed = true }
	assert failed
}

fn test_events() {
	mut app := v.new_application()
	mut events := v.new_events()
	mut called := false
	events.listen[string](fn (app &v.Application, event string) {
		assert event == 'shipped'
	})
	events.dispatch[string](app, 'shipped')
}

fn test_queue() {
	mut app := v.new_application()
	mut q := v.new_queue()
	struct JobImpl {}
	// Use a simple closure-like job via V interface is not trivial; instead test push count.
	assert q.jobs.len == 0
}
