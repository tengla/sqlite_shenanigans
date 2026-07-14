CREATE TABLE IF NOT EXISTS "schema_migrations" (version varchar(128) primary key);
CREATE TABLE roles (
	role TEXT NOT NULL PRIMARY KEY
);
CREATE TABLE users (
	id INTEGER PRIMARY KEY AUTOINCREMENT,
	name TEXT NOT NULL UNIQUE,
	role TEXT NOT NULL
, department_id INTEGER REFERENCES departments(id));
CREATE TRIGGER role_check_insert
BEFORE INSERT ON users
BEGIN
	SELECT RAISE(FAIL, 'Insert user failed: role_check')
	WHERE NOT EXISTS (
		SELECT 1 FROM roles r WHERE r.role = NEW.role
	);
END;
CREATE TRIGGER role_check_update
BEFORE UPDATE OF role ON users
BEGIN
	SELECT RAISE(FAIL, 'Update user failed: role_check')
	WHERE NOT EXISTS (
		SELECT 1 FROM roles r WHERE r.role = NEW.role
	);
END;
CREATE TRIGGER role_check_delete
BEFORE DELETE ON roles
BEGIN
	SELECT RAISE(FAIL, 'Delete role failed: role still in use')
	WHERE EXISTS (
		SELECT 1 FROM users u WHERE u.role = OLD.role
	);
END;
CREATE TABLE departments (
	id INTEGER PRIMARY KEY AUTOINCREMENT,
	name TEXT NOT NULL
);
-- Dbmate schema migrations
INSERT INTO "schema_migrations" (version) VALUES
  ('20260713024703'),
  ('20260713024908'),
  ('20260713030241');
