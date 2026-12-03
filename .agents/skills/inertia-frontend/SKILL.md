# Inertia Frontend

Inertia v3 pages, shared props, forms, and Vite assets (adapted from Laravel
Go's `inertia-frontend` skill).

## Pages

React + TypeScript + Tailwind pages live in `resources/js/pages/`
(`Welcome.tsx` is the starter). Handlers answer with
`laravel.inertia_response`:

```v
return laravel.inertia_response(mut ctx, 'Welcome', {'name': 'Laravel V'}, ctx.req.url)
```

Non-Inertia clients receive the same payload as JSON, which is what feature
tests assert on (`assert_see(ctx, 'Welcome')`).

## Conventions

- Component name matches the file (`Welcome.tsx` → `'Welcome'`).
- Props are `map[string]string`; keep them flat and serializable.
- Shared props (app name, flash status) are assembled per request at the
  call site — the Go `Share` middleware equivalent is an explicit helper,
  not a global.
- Forms post to `/api/*` routes with Bearer tokens (see
  `docs/tutorial-api-auth.md`); validation errors keep the stable
  `field reason` text format.

## Assets

Vite builds into `public/build/` with `manifest.json`; reference with
`asset()` / `mix()` / Vite helpers (see `docs/frontend.md`). SSR and
deferred/live props follow the Inertia adapter in `laravel/inertia.v` —
check `docs/laravel-go-parity.md` for the current SSR gap before promising
it. Typecheck with `npm run types:check`, lint with `npm run check`.
