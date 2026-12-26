import { Router } from 'express';
import {
  listSkills,
  getSkillById,
  createSkill,
  updateSkill,
  updateSkillStatus,
  deleteSkill,
} from '../data/repository.js';
import { validateSkillPayload, VALID_SKILL_STATUSES } from '../middleware/validate.js';

const router = Router();

router.get('/', async (req, res, next) => {
  try {
    const items = await listSkills(req.query);
    res.json({ data: items, count: items.length });
  } catch (err) {
    next(err);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    const item = await getSkillById(req.params.id);
    if (!item) return res.status(404).json({ error: 'Skill record not found.' });
    res.json({ data: item });
  } catch (err) {
    next(err);
  }
});

router.post('/', async (req, res, next) => {
  try {
    const payload = validateSkillPayload(req.body);
    const created = await createSkill(payload);
    res.status(201).json({ data: created });
  } catch (err) {
    next(err);
  }
});

router.put('/:id', async (req, res, next) => {
  try {
    const payload = validateSkillPayload(req.body);
    const updated = await updateSkill(req.params.id, payload);
    if (!updated) return res.status(404).json({ error: 'Skill record not found.' });
    res.json({ data: updated });
  } catch (err) {
    next(err);
  }
});

router.patch('/:id/status', async (req, res, next) => {
  try {
    const { status, adminNote, isAvailable } = req.body || {};
    if (status !== undefined && !VALID_SKILL_STATUSES.includes(status)) {
      return res.status(400).json({ error: 'Invalid status value.' });
    }
    const updated = await updateSkillStatus(req.params.id, { status, adminNote, isAvailable });
    if (!updated) return res.status(404).json({ error: 'Skill record not found.' });
    res.json({ data: updated });
  } catch (err) {
    next(err);
  }
});

router.delete('/:id', async (req, res, next) => {
  try {
    const deleted = await deleteSkill(req.params.id);
    if (!deleted) return res.status(404).json({ error: 'Skill record not found.' });
    res.json({ deleted: true, id: Number(req.params.id) });
  } catch (err) {
    next(err);
  }
});

export default router;
