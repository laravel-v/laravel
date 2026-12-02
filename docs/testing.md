# Testing

Run all tests:

```sh
v test tests/
```

Run a single test file:

```sh
v test tests/http_test.v
```

HTTP tests use `veb.render_request` to dispatch requests without starting
a network listener.