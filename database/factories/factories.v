module factories

import app.models

// new_task builds a Task for tests and seeders without touching the DB.
// Pass explicit fields to override the defaults:
//
// ```v
// task := factories.new_task('Write docs')
// ```
pub fn new_task(title string) models.Task {
	return models.Task{
		title: title
	}
}

// new_post builds a Post for tests and seeders.
pub fn new_post(title string, body string) models.Post {
	return models.Post{
		title: title
		body:  body
	}
}
