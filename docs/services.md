# Services

## ORM

```text
mut orm := v.new_orm(':memory:') or { panic(err) }
orm.create_table[models.Task]() or { panic(err) }
orm.save[models.Task](task) or { panic(err) }
tasks := orm.all[models.Task]()
```

## Cache

```text
mut cache := v.new_cache()
cache.put('key', 'value', 60)
value := cache.get[string]('key') or { '' }
```

## Validation

```text
validator := v.new_validator()
data := validator.validate(input, rules) or { panic(err) }
```

## Events

```text
mut events := v.new_events()
events.listen[string](handler)
events.dispatch[string](app, 'shipped')
```

## Queues

```text
mut queue := v.new_queue()
queue.push(job)
queue.work(mut app)
```