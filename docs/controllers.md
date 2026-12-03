# Controllers

Controllers are plain V structs whose methods handle requests. No base class, no magic.

## Basic Controllers

```v
module controllers

import veb
import laravel
import app.models

pub struct TaskController {}

pub fn (c TaskController) index(mut ctx laravel.Context) veb.Result {
    tasks := ctx.app.make[laravel.ORM]().all[models.Task]()
    return ctx.json(tasks)
}
```

Register methods as route handlers — the method value satisfies `HandlerFn`:

```v
r.get('/tasks', controllers.TaskController{}.index)
r.post('/tasks', controllers.TaskController{}.store)
```

## Handling Input

Resolve services through `ctx.app`. Validate before writing:

```v
pub fn (c TaskController) store(mut ctx laravel.Context) veb.Result {
    if ctx.req.data.len > 255 {
        return ctx.text('payload too large')
    }
    validator := ctx.app.make[laravel.Validator]()
    data := validator.validate({
        'title': ctx.req.data
    }, {
        'title': 'required|max:255'
    }) or {
        return ctx.text(err.msg())
    }
    mut orm := ctx.app.make[laravel.ORM]()
    task := models.Task{ title: data['title'] or { '' } }
    orm.save[models.Task](task) or {
        return ctx.server_error(err.msg())
    }
    return ctx.json(task)
}
```

> [!TIP]
> Controllers stay testable because every dependency comes from `ctx.app`. In tests, bind an in-memory ORM and dispatch with `test_request()` — see [Testing](testing.md).

## Scaffolding

```sh
v run . make:controller Task
v run . make:model Task
```

This writes `app/controllers/task_controller.v` and `app/models/task.v` stubs. Expand them with `index / show / store / update / destroy` methods as your API grows.

Next: [Requests & Responses](requests-responses.md) · [Validation](validation.md) · [Routing](routing.md)
