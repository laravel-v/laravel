module broadcast

import veb
import laravel

// auth answers `/broadcasting/auth`, mirroring Laravel Go's channel
// authorization routes. Private channels require a valid Bearer token;
// guests receive 403 automatically — no session, no container lookup in
// the route file (the single `ctx.auth()` accessor resolves the guard).
pub fn auth(mut ctx laravel.Context) veb.Result {
	guard := ctx.auth()
	token := ctx.get_custom_header('Authorization') or { '' }
	guard.verify_token(token.all_after('Bearer ')) or {
		return ctx.text('Forbidden')
	}
	return ctx.json({
		'auth': 'ok'
	})
}
