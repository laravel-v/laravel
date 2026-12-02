# Laravel V Agent Guide

## Build and Test

```sh
v -check main.v
v test tests/
v run .
```

## Key Conventions

- Use `import laravel.v` and refer to framework types as `v.Application`.
- Resolve services with `app.make[v.Service]()` or `app.mut_router()`.
- Register service providers in `bootstrap/app.v`.
- Add routes in `routes/web.v`.
- Controllers use `mut ctx v.Context` and access services via `ctx.app`.
- Run `v fmt -w .` before committing.
```