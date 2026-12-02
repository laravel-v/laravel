module laravel

// openapi_json generates a minimal OpenAPI document from routes.
pub fn openapi_json(title string, routes []Route) string {
	mut out := '{"openapi":"3.0.0","info":{"title":"' + title + '","version":"0.1.0"},"paths":{'
	mut first := true
	for route in routes {
		if !first {
			out += ','
		}
		first = false
		out += '"' + route.path + '":{"' + route.method.to_lower() + '":{"summary":"' + route.path + '"}}'
	}
	out += '}}'
	return out
}