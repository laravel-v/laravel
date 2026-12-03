module laravel

import veb
import net.http

pub fn test_request(app &Application, method string, url string, data string) !&veb.Context {
	mut veb_app := new_app(app)
	mut req := http.Request{
		method: http.method_from_str(method)
		url:    url
		data:   data
	}
	return veb.render_request[App, Context](mut veb_app, req)
}
