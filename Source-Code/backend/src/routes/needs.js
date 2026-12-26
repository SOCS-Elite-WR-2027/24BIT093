import { Router } from 'express';
import { listNeeds, createNeed, updateNeed, deleteNeed } from '../data/repository.js';
import { validateNeedPayload, VALID_NEED_STATUSES } from '../middleware/validate.js';

const router = Router();

router.get('/', async (req, res, next) => {
  try {
    const items = await listNeeds(req.query);
    res.json({ data: items, count: items.length });
  } catch (err) {
    next(err);
  }
});

router.post('/', async (req, res, next) => {
  try {
    const payload = validateNeedPayload(req.body);
    const created = await createNeed(payload);
    res.status(201).json({ data: created });
  } catch (err) {
    next(err);
  }
});

router.put('/:id', async (req, res, next) => {
  try {
    const payload = validateNeedPayload(req.body);
    const updated = await updateNeed(req.params.id, payload);
    if (!updated) return res.status(404).json({ error: 'Community need not found.' });
    res.json({ data: updated });
  } catch (err) {
    next(err);
  }
});

router.patch('/:id/status', async (req, res, next) => {
  try {
    const { status, matchedSkillId, followUpNote } = req.body || {};
    if (status !== undefined && !VALID_NEED_STATUSES.includes(status)) {
      return res.status(400).json({ error: 'Invalid need status.' });
    }
    const updated = await updateNeed(req.params.id, { status, matchedSkillId, followUpNote });
    if (!updated) return res.status(404).json({ error: 'Community need not found.' });
    res.json({ data: updated });
  } catch (err) {
    next(err);
  }
});

router.delete('/:id', async (req, res, next) => {
  try {
    const deleted = await deleteNeed(req.params.id);
    if (!deleted) return res.status(404).json({ error: 'Community need not found.' });
    res.json({ deleted: true, id: Number(req.params.id) });
  } catch (err) {
    next(err);
  }
});

export default router;
