export const CATEGORIES = [
  'Home Repair',
  'Tutoring',
  'Health & Care',
  'Tech Support',
  'Gardening',
  'Cooking',
  'Crafts',
  'Transport',
  'Other',
];

export const PROFICIENCIES = ['Beginner', 'Intermediate', 'Experienced', 'Certified'];

export const URGENCIES = ['Low', 'Medium', 'High'];

export const ZONES = [
  'Block A — Maple Court',
  'Block B — Cedar Lane',
  'Block C — Banyan Park',
  'Block D — Lakeview',
];

export const SKILL_STATUS_META = {
  verified: {
    label: 'Verified',
    classes:
      'bg-emerald-50 text-emerald-700 border-emerald-200 dark:bg-emerald-950/50 dark:text-emerald-300 dark:border-emerald-800',
  },
  pending: {
    label: 'Pending',
    classes:
      'bg-amber-50 text-amber-700 border-amber-200 dark:bg-amber-950/50 dark:text-amber-300 dark:border-amber-800',
  },
  flagged: {
    label: 'Flagged',
    classes:
      'bg-rose-50 text-rose-700 border-rose-200 dark:bg-rose-950/50 dark:text-rose-300 dark:border-rose-800',
  },
  archived: {
    label: 'Archived',
    classes:
      'bg-slate-100 text-slate-600 border-slate-200 dark:bg-slate-800 dark:text-slate-300 dark:border-slate-700',
  },
};

export const NEED_STATUS_META = {
  open: {
    label: 'Open',
    classes:
      'bg-sky-50 text-sky-700 border-sky-200 dark:bg-sky-950/50 dark:text-sky-300 dark:border-sky-800',
  },
  matched: {
    label: 'Matched',
    classes:
      'bg-amber-50 text-amber-700 border-amber-200 dark:bg-amber-950/50 dark:text-amber-300 dark:border-amber-800',
  },
  resolved: {
    label: 'Resolved',
    classes:
      'bg-emerald-50 text-emerald-700 border-emerald-200 dark:bg-emerald-950/50 dark:text-emerald-300 dark:border-emerald-800',
  },
};

export const URGENCY_META = {
  Low: 'bg-slate-100 text-slate-600 dark:bg-slate-800 dark:text-slate-300',
  Medium: 'bg-amber-100 text-amber-800 dark:bg-amber-950/60 dark:text-amber-300',
  High: 'bg-rose-100 text-rose-700 dark:bg-rose-950/60 dark:text-rose-300',
};
