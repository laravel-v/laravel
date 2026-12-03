# Database & ORM

Laravel V uses V's built-in SQL ORM over SQLite. One `ORM` instance wraps a
single connection.

## Opening a connection

```text
mut orm := laravel.new_orm(':memory:') or { panic(err) }
```

## Creating tables

```text
orm.create_table[models.Task]() or { panic(err) }
```

Struct tags such as `@[table: 'tasks']` and `@[primary; sql: serial]` describe
the table mapping.

## Reading and writing

```text
orm.save[models.Task](task) or { panic(err) }
tasks := orm.all[models.Task]()
task := orm.find[models.Task](1) or { panic(err) }
```

## Raw SQL and migrations

Use `exec_raw` for arbitrary statements. `run_migrations` executes sorted `.sql`
files, `run_rollback` executes `.down.sql` files in reverse order, and
`run_seeds` executes seed files.
