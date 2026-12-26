import express from 'express';
import cors from 'cors';
import { env } from './config/env.js';
import healthRouter from './routes/health.js';
import skillsRouter from './routes/skills.js';
import residentsRouter from './routes/residents.js';
import needsRouter from './routes/needs.js';
import summaryRouter from './routes/summary.js';
import { errorHandler, notFoundHandler } from './middleware/errorHandler.js';

export function createApp() {
  const app = express();

  app.use(
    cors({
      origin: env.corsOrigin.split(',').map((s) => s.trim()),
      credentials: false,
    })
  );
  app.use(express.json({ limit: '1mb' }));

  app.get('/', (_req, res) => {
    res.json({
      name: 'Skillora API',
      status: 'running',
      endpoints: ['/api/health', '/api/skills', '/api/residents', '/api/needs', '/api/summary'],
    });
  });

  app.use('/api/health', healthRouter);
  app.use('/api/skills', skillsRouter);
  app.use('/api/residents', residentsRouter);
  app.use('/api/needs', needsRouter);
  app.use('/api/summary', summaryRouter);

  app.use(notFoundHandler);
  app.use(errorHandler);

  return app;
}
