import { Router } from 'express';
import { getDbState } from '../db/pool.js';

const router = Router();

router.get('/', (_req, res) => {
  res.json({
    status: 'ok',
    service: 'Skillora API',
    timestamp: new Date().toISOString(),
    database: getDbState(),
  });
});

export default router;
