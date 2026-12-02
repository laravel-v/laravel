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