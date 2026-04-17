-- Run this once against your local Postgres:
--   createdb auth_db
--   psql auth_db -f schema.sql

CREATE TABLE IF NOT EXISTS users (
  id         SERIAL PRIMARY KEY,
  name       TEXT NOT NULL,
  email      TEXT UNIQUE NOT NULL,
  password   TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- UNIQUE already creates an index, but an explicit named one is handy if you
-- later want to search case-insensitively (citext) or add partial indexes.
