# Services

## ORM

```text
mut orm := laravel.new_orm(':memory:') or { panic(err) }
orm.create_table[models.Task]() or { panic(err) }
orm.save[models.Task](task) or { panic(err) }
tasks := orm.all[models.Task]()
```

## Cache

```text
mut cache := laravel.new_cache()
cache.put('key', 'value', 60)
value := cache.get[string]('key') or { '' }
```

## Validation

```text
validator := laravel.new_validator()
data := validator.validate(input, rules) or { panic(err) }
```

## Events

```text
mut events := laravel.new_events()
events.listen[string](handler)
events.dispatch[string](app, 'shipped')
```

## Queues

```text
mut queue := laravel.new_queue()
queue.push(job)
queue.work(mut app)
```

## Sessions

```text
mut session := laravel.new_session()
session.put('user', 'alice')
value := session.get('user') or { '' }
```

## Passwords

```text
auth := laravel.new_auth()
hash := auth.hash_password('secret') or { panic(err) }
ok := auth.check_password('secret', hash)
```

## Workflows

```text
mut workflow := laravel.new_workflow('demo')
workflow.set('status', 'done')
workflow.load()
```