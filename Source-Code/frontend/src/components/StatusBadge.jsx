import { SKILL_STATUS_META, NEED_STATUS_META } from '../utils/constants.js';

export function StatusBadge({ status, type = 'skill' }) {
  const map = type === 'need' ? NEED_STATUS_META : SKILL_STATUS_META;
  const meta = map[status] || {
    label: status || 'Unknown',
    classes: 'bg-slate-100 text-slate-600 border-slate-200 dark:bg-slate-800 dark:text-slate-300',
  };

  return (
    <span
      className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-medium ${meta.classes}`}
    >
      {meta.label}
    </span>
  );
}
