# Artisan CLI & MCP

`main.v` is both the HTTP entry point and an artisan-style CLI. The same actions are exposed as MCP tools for AI agents (`v run . mcp`).

## CLI Commands

| Command | Description |
| ------- | ----------- |
| `v run .` | Serve on `:8080` |
| `v run . migrate` | Create tables (`bootstrap.migrate()`) |
| `v run . seed` | Insert sample data (`bootstrap.seed()`) |
| `v run . make:controller Name` | Scaffold `app/controllers/name_controller.v` |
| `v run . make:model Name` | Scaffold `app/models/name.v` |
| `v run . queue:work` | Run all pending jobs, then print `queue processed` |
| `v run . new my-app` | Scaffold a new project directory |
| `v run . mcp` | Start the MCP server on stdio |

```sh
v run . make:controller Task
v run . make:model Task
v run . migrate && v run . seed
```

## MCP Tools

For agents, `v run . mcp` serves these tools over stdio:

| Tool | Description |
| ---- | ----------- |
| `migrate` / `seed` | Same as CLI |
| `make_controller` / `make_model` | Args: `{"name": "Task"}` |
| `queue_work` | Process jobs |
| `route_list` | `METHOD path` per line |
| `app_info` | Version string |
| `model_list` / `controller_list` / `view_list` / `workflow_list` | Directory listings |
| `queue_status` | `jobs: N` |

## Adding Commands

Extend the `match args[0]` block in `main.v`, following the existing pattern:

```v
'cache:clear' {
    mut app := bootstrap.boot()
    mut cache := app.make[laravel.Cache]()
    cache.flush()
    println('cache cleared')
    return
}
```

Next: [Testing](testing.md) · [Deployment](deployment.md)
