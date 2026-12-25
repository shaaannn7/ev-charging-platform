import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { Pool } from 'pg';

const MIGRATIONS_DIR = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../migrations');

export async function runMigrations(
  databaseUrl: string,
  direction: 'up' | 'down' = 'up',
): Promise<string[]> {
  const pool = new Pool({ connectionString: databaseUrl });
  const client = await pool.connect();
  const executed: string[] = [];

  try {
    await client.query(`
      CREATE TABLE IF NOT EXISTS schema_migrations (
        version text PRIMARY KEY,
        applied_at timestamptz NOT NULL DEFAULT now()
      );
    `);

    const files = fs
      .readdirSync(MIGRATIONS_DIR)
      .filter((f) => f.endsWith(`.${direction}.sql`))
      .sort((a, b) => (direction === 'up' ? a.localeCompare(b) : b.localeCompare(a)));

    for (const file of files) {
      const version = file.replace(/\.(up|down)\.sql$/, '');
      const exists = await client.query<{ version: string }>(
        'SELECT version FROM schema_migrations WHERE version = $1',
        [version],
      );

      if (direction === 'up' && exists.rowCount) continue;
      if (direction === 'down' && !exists.rowCount) continue;

      const sql = fs.readFileSync(path.join(MIGRATIONS_DIR, file), 'utf8');
      await client.query('BEGIN');
      try {
        await client.query(sql);
        if (direction === 'up') {
          await client.query('INSERT INTO schema_migrations(version) VALUES ($1)', [version]);
        } else {
          await client.query('DELETE FROM schema_migrations WHERE version = $1', [version]);
        }
        await client.query('COMMIT');
        executed.push(version);
      } catch (err) {
        await client.query('ROLLBACK');
        throw err;
      }
    }
    return executed;
  } finally {
    client.release();
    await pool.end();
  }
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const dir = (process.argv[2] === 'down' ? 'down' : 'up') as 'up' | 'down';
  const url = process.env.DATABASE_URL;
  if (!url) {
    console.error('DATABASE_URL is required');
    process.exit(1);
  }
  runMigrations(url, dir)
    .then((list) => console.log(`migrations ${dir}: ${list.length ? list.join(', ') : 'none pending'}`))
    .catch((err) => {
      console.error(err);
      process.exit(1);
    });
}
