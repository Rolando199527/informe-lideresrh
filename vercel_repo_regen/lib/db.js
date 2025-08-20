// lib/db.js
const { Pool } = require('pg');
const pool = new Pool({
  connectionString: process.env.DATABASE_URL || undefined,
  host: process.env.DB_HOST || undefined,
  port: process.env.DB_PORT ? Number(process.env.DB_PORT) : undefined,
  database: process.env.DB_NAME || undefined,
  user: process.env.DB_USER || process.env.DB_USERNAME || undefined,
  password: process.env.DB_PASSWORD || undefined,
  ssl: (process.env.DB_SSL === 'true' || process.env.POSTGRES_SSL === 'true')
    ? { rejectUnauthorized: false }
    : undefined,
});
module.exports = {
  query: (text, params) => pool.query(text, params),
  pool,
};
