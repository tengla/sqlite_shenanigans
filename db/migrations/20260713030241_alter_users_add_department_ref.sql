-- migrate:up

ALTER TABLE users ADD COLUMN department_id INTEGER REFERENCES departments(id);

-- migrate:down

ALTER TABLE users DROP COLUMN department_id;

