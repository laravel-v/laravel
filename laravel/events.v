module laravel

// EventFn is a typed event handler.
pub type EventFn[T] = fn (&Application, T)

// Events is a simple typed event dispatcher.
pub struct Events {
mut:
	listeners map[string][]voidptr
}

pub fn new_events() Events {
	return Events{
		listeners: map[string][]voidptr{}
	}
}

pub fn (mut e Events) listen[T](handler fn (&Application, T)) {
	key := service_key[T]()
	ptr := voidptr(handler)
	if key in e.listeners {
		e.listeners[key] << ptr
	} else {
		e.listeners[key] = [ptr]
	}
}

pub fn (e Events) dispatch[T](app &Application, event T) {
	key := service_key[T]()
	if ptrs := e.listeners[key] {
		for ptr in ptrs {
			cb := EventFn[T](ptr)
			cb(app, event)
		}
	}
}
