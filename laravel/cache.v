module laravel
// Cache is an in-memory cache with string values.
pub struct Cache {
mut:
	store map[string]string
}

pub fn new_cache() Cache {
	return Cache{
		store: map[string]string{}
	}
}

pub fn (mut c Cache) put(key string, value string, seconds int) {
	_ = seconds
	c.store[key] = value
}

pub fn (c Cache) get[T](key string) ?T {
	dummy := T{}
	_ = dummy
	$if T is string {
		val := c.store[key] or { return none }
		return val
	} $else {
		return none
	}
}

pub fn (mut c Cache) forget(key string) {
	c.store.delete(key)
}
