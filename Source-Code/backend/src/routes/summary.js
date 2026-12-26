import { Router } from 'express';
import { getDirectorySummary, resetDemoData } from '../data/repository.js';
import { getDbState } from '../db/pool.js';

const router = Router();

function formatPlainTextReport(summary, dbState) {
  const lines = [
    'SKILLORA — COMMUNITY SKILL DIRECTORY SUMMARY',
    '='.repeat(48),
    `Generated: ${new Date(summary.generatedAt).toLocaleString()}`,
    `Storage:   ${dbState.mode === 'mysql' ? 'MySQL (persistent)' : 'In-memory demo mode'}`,
    '',
    'OVERVIEW',
    `- Active Skill Listings : ${summary.totals.totalSkills}`,
    `- Residents Listed      : ${summary.totals.uniqueResidents}`,
    `- Available Now         : ${summary.totals.availableNow}`,
    `- Verified Listings     : ${summary.totals.verifiedCount}`,
    `- Pending Review        : ${summary.totals.pendingCount}`,
    `- Flagged Listings      : ${summary.totals.flaggedCount}`,
    `- Open Community Needs  : ${summary.totals.openNeeds}`,
    `- Matched Needs         : ${summary.totals.matchedNeeds}`,
    `- Resolved Needs        : ${summary.totals.resolvedNeeds}`,
    '',
    'SKILLS BY CATEGORY',
    ...summary.byCategory.map((c) => `- ${c.category.padEnd(18)} : ${c.count}`),
    '',
    'SKILLS BY NEIGHBOURHOOD ZONE',
    ...summary.byZone.map((z) => `- ${z.zone.padEnd(26)} : ${z.count}`),
    '',
    'RECENT ADDITIONS',
    ...summary.recentSkills.map(
      (s) => `- ${s.title} (${s.category}) — ${s.residentName}, ${s.zone} [${s.status}]`
    ),
  ];
  return lines.join('\n');
}

router.get('/', async (_req, res, next) => {
  try {
    const summary = await getDirectorySummary();
    res.json({ data: summary, database: getDbState() });
  } catch (err) {
    next(err);
  }
});

router.get('/export', async (_req, res, next) => {
  try {
    const summary = await getDirectorySummary();
    const text = formatPlainTextReport(summary, getDbState());
    res.json({ data: { text, generatedAt: summary.generatedAt } });
  } catch (err) {
    next(err);
  }
});

router.post('/reset-demo', async (_req, res, next) => {
  try {
    const summary = await resetDemoData();
    res.json({ data: summary, message: 'Demo records reset to initial sample directory.' });
  } catch (err) {
    err.statusCode = 400;
    next(err);
  }
});

export default router;
