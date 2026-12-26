import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import mysql from 'mysql2/promise';
import { env } from '../config/env.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

async function initDatabase() {
  console.log(`Connecting to MySQL at ${env.db.host}:${env.db.port} as ${env.db.user}...`);

  const connection = await mysql.createConnection({
    host: env.db.host,
    port: env.db.port,
    user: env.db.user,
    password: env.db.password,
    multipleStatements: true,
  });

  try {
    const schemaSql = await fs.readFile(path.join(__dirname, 'schema.sql'), 'utf8');
    const seedSql = await fs.readFile(path.join(__dirname, 'seed.sql'), 'utf8');

    await connection.query(schemaSql);
    console.log(`Schema ensured for database "${env.db.database}".`);

    await connection.query(seedSql);
    console.log('Seed data inserted (existing records skipped via INSERT IGNORE).');
  } finally {
    await connection.end();
  }
}

initDatabase().catch((err) => {
  console.error('Failed to initialize MySQL database:', err.message);
  process.exit(1);
});
