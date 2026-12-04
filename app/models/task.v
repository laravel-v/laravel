module models

@[table: 'tasks']
pub struct Task {
pub mut:
	id        int @[primary; sql: serial]
	title     string
	completed bool
	user_id   int
}

pub fn (t Task) is_pending() bool {
	return !t.completed
}

// validate implements laravel.Validatable: domain invariants checked at
// compile time (the method must exist), without runtime rule strings.
pub fn (t Task) validate() ! {
	if t.title == '' {
		return error('validation: title is required')
	}
	if t.title.len > 255 {
		return error('validation: title exceeds max length')
	}
}
