module laravel
// Auth provides minimal authentication helpers.
pub struct Auth {}

pub fn new_auth() Auth {
	return Auth{}
}

pub fn (a Auth) check_token(token string) bool {
	return token != ''
}

pub fn (a Auth) user_from_token(token string) ?string {
	if token == '' {
		return none
	}
	return token
}
