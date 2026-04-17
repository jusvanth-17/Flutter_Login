import pkg from 'pg';
import dotenv from 'dotenv';

dotenv.config();

const { Pool } = pkg;

// The `pg` Pool automatically picks up PG* env vars (PGUSER, PGHOST, PGPORT,
// PGDATABASE, PGPASSWORD) — we keep the config empty so those are used.
// This makes it easy to swap between local dev and production by changing env.
const pool = new Pool();

pool.on('error', (err) => {
  console.error('Unexpected Postgres pool error:', err);
  process.exit(1);
});

export default pool;
