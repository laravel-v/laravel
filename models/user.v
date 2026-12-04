module models

// CurrentUser is the authenticated user carried by the session guard,
// mirroring Laravel Go's `models.CurrentUser`. It is a plain struct —
// guards construct it from a token or session value (see docs/authentication.md).
pub struct CurrentUser {
pub:
	id    int
	name  string
	email string
}

// is_guest reports whether no user is signed in (id == 0).
pub fn (u CurrentUser) is_guest() bool {
	return u.id == 0
}
