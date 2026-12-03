# Production Deployment

1. Build with `v -prod .`.
2. Run database migrations with `v run . migrate`.
3. Seed initial data with `v run . seed`.
4. Start workers with `v run . queue:work`.
5. Serve behind a reverse proxy (nginx/Caddy) with TLS.
6. Set a durable SQLite path or migrate to a production database.
7. Monitor logs and use `VJOBS` appropriate for the host.