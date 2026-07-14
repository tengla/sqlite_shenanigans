-- migrate:up

CREATE TABLE IF NOT EXISTS roles (
	role TEXT NOT NULL PRIMARY KEY
);

INSERT OR IGNORE INTO roles (role) VALUES ('admin'), ('moderator'), ('user');

CREATE TABLE IF NOT EXISTS users (
	id INTEGER PRIMARY KEY AUTOINCREMENT,
	name TEXT NOT NULL UNIQUE,
	role TEXT NOT NULL
);

CREATE TRIGGER IF NOT EXISTS role_check_insert
BEFORE INSERT ON users
BEGIN
	SELECT RAISE(FAIL, 'Insert user failed: role_check')
	WHERE NOT EXISTS (
		SELECT 1 FROM roles r WHERE r.role = NEW.role
	);
END;

CREATE TRIGGER IF NOT EXISTS role_check_update
BEFORE UPDATE OF role ON users
BEGIN
	SELECT RAISE(FAIL, 'Update user failed: role_check')
	WHERE NOT EXISTS (
		SELECT 1 FROM roles r WHERE r.role = NEW.role
	);
END;

CREATE TRIGGER IF NOT EXISTS role_check_delete
BEFORE DELETE ON roles
BEGIN
	SELECT RAISE(FAIL, 'Delete role failed: role still in use')
	WHERE EXISTS (
		SELECT 1 FROM users u WHERE u.role = OLD.role
	);
END;

-- migrate:down

DROP TRIGGER role_check_delete;
DROP TRIGGER role_check_update;
DROP TRIGGER role_check_insert;
DROP TABLE users;
DROP TABLE roles;

