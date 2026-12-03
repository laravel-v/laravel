module events

// UserRegistered fires after a user signs up. Listeners subscribe with
// `events_bus` typed dispatch:
//
// ```v
// mut evts := app.make[laravel.Events]()
// evts.dispatch(app, events.UserRegistered{ user_id: 1, email: 'a@x.io' })
// ```
pub struct UserRegistered {
pub:
	user_id int
	email   string
}
