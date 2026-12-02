module laravel

// Session is an in-memory session store.
pub struct Session {
mut:
	values map[string]string
}

pub fn new_session() Session {
	return Session{
		values: map[string]string{}
	}
}

pub fn (mut s Session) put(key string, value string) {
	s.values[key] = value
}

pub fn (s Session) get(key string) ?string {
	val := s.values[key] or { return none }
	return val
}

pub fn (mut s Session) forget(key string) {
	s.values.delete(key)
}