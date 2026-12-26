import { Router } from 'express';
import { listResidents } from '../data/repository.js';

const router = Router();

router.get('/', async (req, res, next) => {
  try {
    const residents = await listResidents(req.query);
    res.json({ data: residents, count: residents.length });
  } catch (err) {
    next(err);
  }
});

export default router;
