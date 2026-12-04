module models

// Post is a blog post. Plain struct, no base class — the ORM maps it to
// the `posts` table (see database/migrations/).
@[table: 'posts']
pub struct Post {
pub mut:
	id    int @[primary; sql: serial]
	title string
	body  string
}

// excerpt returns the first 140 characters of the body.
pub fn (p Post) excerpt() string {
	if p.body.len <= 140 {
		return p.body
	}
	return p.body[..140] + '…'
}
