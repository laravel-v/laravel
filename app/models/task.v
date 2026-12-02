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
