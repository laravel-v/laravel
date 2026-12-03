module routes

import veb
import laravel

// channels registers the broadcasting authorization routes, mirroring
// Laravel Go's routes/channels.go. Private channels require a valid Bearer
// token; guests receive 403 automatically.
pub fn channels(mut r &laravel.Router, cfg &laravel.Config) {
	_ = cfg
	r.post('/broadcasting/auth', channels_auth)
}

fn channels_auth(mut ctx laravel.Context) veb.Result {
	auth := ctx.app.make[laravel.Auth]()
	token := ctx.get_custom_header('Authorization') or { '' }
	auth.verify_token(token.all_after('Bearer ')) or {
		return ctx.text('Forbidden')
	}
	return ctx.json({
		'auth': 'ok'
	})
}
