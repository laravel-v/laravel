module laravel

import db.sqlite

// ORM wraps a SQLite connection.
@[heap]
pub struct ORM {
mut:
	db sqlite.DB
}

pub fn new_orm(path string) !ORM {
	mut db := sqlite.connect(path) or { return err }
	return ORM{
		db: db
	}
}

pub fn (o ORM) exec_raw(sql_stmt string) ! {
	o.db.exec(sql_stmt) or { return err }
}

pub fn (o ORM) create_table[T]() ! {
	sql o.db {
		create table T
	} or { return err }
}

pub fn (o ORM) save[T](item T) ! {
	sql o.db {
		insert item into T
	} or { return err }
}

pub fn (o ORM) all[T]() []T {
	res := sql o.db {
		select from T
	} or { return []T{} }
	return res
}

pub fn (o ORM) find[T](id int) !T {
	res := sql o.db {
		select from T where id == id
	} or { return err }
	if res.len == 0 {
		return error('orm: record not found')
	}
	return res[0]
}
