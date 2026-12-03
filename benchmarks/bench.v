module main

import net.http
import sync
import time

fn run(url string, n int, c int) {
	mut wg := sync.new_waitgroup()
	sem := chan int{cap: c}
	start := time.now()
	for i in 0 .. n {
		wg.go(fn [url, sem] () {
			sem <- 1
			defer { <-sem }
			resp := http.get(url) or { return }
			_ = resp.body
		})
	}
	wg.wait()
	dur := time.since(start)
	println('${url}: ${n} reqs in ${dur} = ${f64(n) / dur.seconds():.2f} req/s')
}

fn main() {
	run('http://127.0.0.1:8080/', 20000, 200)
	run('http://127.0.0.1:8000/', 20000, 200)
}
