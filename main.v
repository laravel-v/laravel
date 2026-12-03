module main

import laravel
import bootstrap

// Application entry point, mirroring Laravel Go's `main.go`:
//
// ```go
// func main() {
//     laravel.Run(bootstrap.Options())
// }
// ```
//
// All wiring lives in `bootstrap.options()` (routes, providers, commands).
// `laravel.run` serves HTTP by default and dispatches `v run . <command>`
// to the matching console command from `commands/`.
fn main() {
	laravel.run(bootstrap.options())
}
