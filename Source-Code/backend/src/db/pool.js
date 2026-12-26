import mysql from 'mysql2/promise';
import { env } from '../config/env.js';

let pool = null;
let dbState = {
  mode: 'memory-fallback',
  connected: false,
  message: 'Not yet checked',
};

export function getPool() {
  if (!pool) {
    pool = mysql.createPool({
      host: env.db.host,
      port: env.db.port,
      user: env.db.user,
      password: env.db.password,
      database: env.db.database,
      waitForConnections: true,
      connectionLimit: 10,
      queueLimit: 0,
      connectTimeout: 2500,
    });
  }
  return pool;
}

export async function checkDatabaseConnection() {
  try {
    const activePool = getPool();
    const conn = await activePool.getConnection();
    await conn.ping();
    conn.release();
    dbState = {
      mode: 'mysql',
      connected: true,
      message: `Connected to MySQL (${env.db.host}:${env.db.port}/${env.db.database})`,
    };
    return dbState;
  } catch (err) {
    if (env.dbMode === 'mysql') {
      throw new Error(
        `MySQL connection failed (${err.code || err.message}). Ensure MySQL is running and backend/.env is configured.`
      );
    }
    dbState = {
      mode: 'memory-fallback',
      connected: false,
      message: `MySQL unavailable (${err.code || 'ECONNREFUSED'}). Running in temporary in-memory demo mode; configure MySQL in backend/.env for persistent storage.`,
    };
    return dbState;
  }
}

export function getDbState() {
  return dbState;
}

export function isMysqlActive() {
  return dbState.mode === 'mysql' && dbState.connected;
}
