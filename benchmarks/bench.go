package main

import (
	"fmt"
	"io"
	"net/http"
	"sync"
	"time"
)

// bench.go is the Go twin of bench.v: same load the bench CI uses —
// Laravel V on :8080 vs the Laravel Go bench server on :8000,
// GET / with 20k requests at concurrency 200.
func run(url string, n int, c int) {
	var wg sync.WaitGroup
	sem := make(chan struct{}, c)
	start := time.Now()
	for i := 0; i < n; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			sem <- struct{}{}
			defer func() { <-sem }()
			resp, err := http.Get(url)
			if err != nil {
				return
			}
			io.ReadAll(resp.Body)
			resp.Body.Close()
		}()
	}
	wg.Wait()
	dur := time.Since(start)
	fmt.Printf("URL=%s N=%d concurrency=%d duration=%v reqs/sec=%.2f\n", url, n, c, dur, float64(n)/dur.Seconds())
}

func main() {
	run("http://127.0.0.1:8080/", 20000, 200)
	run("http://127.0.0.1:8000/", 20000, 200)
}
