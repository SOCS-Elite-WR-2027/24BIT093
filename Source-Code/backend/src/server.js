import { env } from './config/env.js';
import { checkDatabaseConnection } from './db/pool.js';
import { createApp } from './app.js';

async function start() {
  const dbState = await checkDatabaseConnection();
  const app = createApp();

  app.listen(env.port, () => {
    console.log(`Skillora API listening on http://localhost:${env.port}`);
    console.log(`Database status: [${dbState.mode}] ${dbState.message}`);
  });
}

start().catch((err) => {
  console.error('Failed to start Skillora API:', err.message);
  process.exit(1);
});
