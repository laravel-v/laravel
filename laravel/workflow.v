module laravel

import json2
import os

// Workflow stores durable state in a JSON file.
pub struct Workflow {
pub:
	id string
mut:
	state map[string]string
	path  string
}

pub fn new_workflow(id string) Workflow {
	return Workflow{
		id: id
		path: 'storage/workflows/${id}.json'
		state: map[string]string{}
	}
}

pub fn (mut w Workflow) set(key string, value string) {
	w.state[key] = value
	w.save()
}

pub fn (w Workflow) get(key string) ?string {
	return w.state[key]
}

pub fn (mut w Workflow) save() {
	os.mkdir_all('storage/workflows') or {}
	os.write_file(w.path, json2.encode(w.state)) or { return }
}

pub fn (mut w Workflow) load() {
	content := os.read_file(w.path) or { return }
	decoded := json2.decode[map[string]string](content) or { return }
	w.state = decoded
}