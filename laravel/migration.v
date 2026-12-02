module laravel

import os

// run_migrations executes every .sql file in a directory.
pub fn run_migrations(mut orm ORM, dir string) ! {
	files := os.ls(dir) or { return err }
	for file in files {
		if !file.ends_with('.sql') {
			continue
		}
		sql_text := os.read_file('${dir}/${file}') or { return err }
		orm.exec_raw(sql_text) or { return err }
	}
}