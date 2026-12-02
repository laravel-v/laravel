module laravel
import veb

// MiddlewareFn runs before a route handler. Return false to stop dispatch.
pub type MiddlewareFn = fn (mut Context) (bool, veb.Result)

// HandlerFn handles an HTTP request.
pub type HandlerFn = fn (mut Context) veb.Result

// Route stores one registered route.
pub struct Route {
pub:
	method     string
	path       string
	handler    HandlerFn = unsafe { nil }
	middleware []string
}

// Router is Laravel V's runtime router.
pub struct Router {
mut:
	app        &Application = unsafe { nil }
	routes     []Route
	middleware map[string]MiddlewareFn
	prefix     string
	group_mw   []string
}

// new_router creates a router bound to an application.
pub fn new_router(app &Application) Router {
	return Router{
		app:        app
		middleware: map[string]MiddlewareFn{}
	}
}

// register_middleware registers a named middleware.
pub fn (mut r Router) register_middleware(name string, mw MiddlewareFn) {
	r.middleware[name] = mw
}

// use adds global middleware names to future routes (best-effort).
pub fn (mut r Router) use(names []string) {
	r.group_mw = names.clone()
}

// add registers a route.
pub fn (mut r Router) add(method string, path string, handler HandlerFn, middleware []string) {
	full_path := normalize_path(r.prefix + path)
	mut mw := r.group_mw.clone()
	mw << middleware
	r.routes << Route{
		method:     method.to_upper()
		path:       full_path
		handler:    handler
		middleware: mw
	}
}

pub fn (mut r Router) get(path string, handler HandlerFn) {
	r.add('GET', path, handler, []string{})
}

pub fn (mut r Router) post(path string, handler HandlerFn) {
	r.add('POST', path, handler, []string{})
}

pub fn (mut r Router) put(path string, handler HandlerFn) {
	r.add('PUT', path, handler, []string{})
}

pub fn (mut r Router) delete(path string, handler HandlerFn) {
	r.add('DELETE', path, handler, []string{})
}

pub fn (mut r Router) patch(path string, handler HandlerFn) {
	r.add('PATCH', path, handler, []string{})
}

// group creates a route group.
pub fn (mut r Router) group(prefix string, cb fn (mut RouterGroup)) {
	mut g := RouterGroup{
		router:     &r
		prefix:     normalize_path(r.prefix + prefix)
		middleware: r.group_mw.clone()
	}
	cb(mut g)
}

// RouterGroup mirrors Laravel route groups.
pub struct RouterGroup {
mut:
	router     &Router
	prefix     string
	middleware []string
}

pub fn (mut g RouterGroup) middleware(name string) {
	g.middleware << name
}

pub fn (mut g RouterGroup) get(path string, handler HandlerFn) {
	g.router.add_with('GET', g.prefix + path, handler, g.middleware)
}

pub fn (mut g RouterGroup) post(path string, handler HandlerFn) {
	g.router.add_with('POST', g.prefix + path, handler, g.middleware)
}

// add_with registers a route with an explicit full path.
pub fn (mut r Router) add_with(method string, path string, handler HandlerFn, middleware []string) {
	full_path := normalize_path(path)
	r.routes << Route{
		method:     method.to_upper()
		path:       full_path
		handler:    handler
		middleware: middleware.clone()
	}
}

// dispatch resolves and runs a route.
pub fn (mut r Router) dispatch(mut ctx Context) veb.Result {
	method := ctx.req.method.str().to_upper()
	path := request_path(ctx.req.url)
	ctx.app = r.app
	for route in r.routes {
		if route.method != method {
			continue
		}
		if !match_path(route.path, path) {
			continue
		}
		for name in route.middleware {
			if mw := r.middleware[name] {
				ok, res := mw(mut ctx)
				if !ok {
					return res
				}
			}
		}
		return route.handler(mut ctx)
	}
	return ctx.not_found()
}

// App is the veb application wrapper.
pub struct App {
	veb.StaticHandler
pub mut:
	application &Application
	router      Router
}

pub fn new_app(application &Application) App {
	return App{
		application: application
		router:      application.router
	}
}

@['/:path...'; get; post; put; patch; delete]
pub fn (mut app App) handle(mut ctx Context, path string) veb.Result {
	_ = path
	return app.router.dispatch(mut ctx)
}

// Context is the Laravel V request context.
@[heap]
pub struct Context {
	veb.Context
pub mut:
	app &Application
}

// helper functions

fn normalize_path(path string) string {
	if path == '' {
		return '/'
	}
	mut p := path
	if !p.starts_with('/') {
		p = '/' + p
	}
	if p.len > 1 && p.ends_with('/') {
		p = p.trim_right('/')
	}
	return p
}

fn request_path(url string) string {
	mut p := url
	idx := p.index('?') or { -1 }
	if idx >= 0 {
		p = p[..idx]
	}
	if p == '' {
		return '/'
	}
	return normalize_path(p)
}

fn match_path(pattern string, actual string) bool {
	if pattern == actual {
		return true
	}
	if pattern == '/*' || pattern == '/:path...' {
		return true
	}
	ps := pattern.trim('/').split('/')
	actual_parts := actual.trim('/').split('/')
	if pattern.ends_with('...') {
		// wildcard tail
		base_len := ps.len - 1
		if actual_parts.len < base_len {
			return false
		}
		for i in 0 .. base_len {
			if !segment_matches(ps[i], safe_segment(actual_parts, i)) {
				return false
			}
		}
		return true
	}
	if ps.len != actual_parts.len {
		return false
	}
	for i in 0 .. ps.len {
		if !segment_matches(ps[i], actual_parts[i]) {
			return false
		}
	}
	return true
}

fn segment_matches(pattern string, actual string) bool {
	if pattern.starts_with(':') {
		return true
	}
	return pattern == actual
}

fn safe_segment(parts []string, idx int) string {
	if idx < parts.len {
		return parts[idx]
	}
	return ''
}
