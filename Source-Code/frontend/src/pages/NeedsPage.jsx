import { useMemo, useState } from 'react';
import { Plus, Link2, CheckCircle2, Pencil, Trash2, HandHelping } from 'lucide-react';
import { StatusBadge } from '../components/StatusBadge.jsx';
import { EmptyState } from '../components/EmptyState.jsx';
import { URGENCY_META } from '../utils/constants.js';
import { formatShortDate } from '../utils/formatters.js';

export function NeedsPage({ needs, onAddNeed, onEditNeed, onDeleteNeed, onQuickStatus }) {
  const [statusFilter, setStatusFilter] = useState('all');

  const filtered = useMemo(() => {
    if (statusFilter === 'all') return needs;
    return needs.filter((n) => n.status === statusFilter);
  }, [needs, statusFilter]);

  return (
    <div className="space-y-5">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h2 className="text-xl font-bold text-slate-900 dark:text-white">
            Community Needs & Follow-ups
          </h2>
          <p className="text-sm text-slate-500 dark:text-slate-400">
            Track neighbourhood requests, match them to skilled residents, and log outcomes.
          </p>
        </div>
        <button
          type="button"
          onClick={onAddNeed}
          className="inline-flex items-center justify-center gap-2 rounded-xl bg-teal-700 px-4 py-2.5 text-sm font-medium text-white shadow-xs transition hover:bg-teal-800"
        >
          <Plus className="h-4 w-4" />
          Log Need
        </button>
      </div>

      <div className="flex flex-wrap gap-2">
        {['all', 'open', 'matched', 'resolved'].map((key) => {
          const active = statusFilter === key;
          const label = key === 'all' ? 'All Requests' : key[0].toUpperCase() + key.slice(1);
          return (
            <button
              key={key}
              type="button"
              onClick={() => setStatusFilter(key)}
              className={`rounded-full px-3.5 py-1.5 text-xs font-medium transition ${
                active
                  ? 'bg-teal-700 text-white'
                  : 'bg-white text-slate-600 ring-1 ring-slate-200 hover:bg-slate-50 dark:bg-slate-900 dark:text-slate-300 dark:ring-slate-800'
              }`}
            >
              {label}
            </button>
          );
        })}
      </div>

      {filtered.length === 0 ? (
        <EmptyState
          icon={HandHelping}
          title="No community needs here"
          description="Post a neighbourhood request so skilled residents can follow up."
          actionLabel="Log Need"
          onAction={onAddNeed}
        />
      ) : (
        <div className="space-y-3">
          {filtered.map((need) => (
            <article
              key={need.id}
              className="rounded-2xl border border-slate-200 bg-white p-5 shadow-xs dark:border-slate-800 dark:bg-slate-900"
            >
              <div className="flex flex-col justify-between gap-3 sm:flex-row sm:items-start">
                <div className="space-y-1.5">
                  <div className="flex flex-wrap items-center gap-2">
                    <StatusBadge status={need.status} type="need" />
                    <span className={`rounded-full px-2.5 py-0.5 text-xs font-medium ${URGENCY_META[need.urgency] || ''}`}>
                      {need.urgency} urgency
                    </span>
                    <span className="rounded-lg bg-slate-100 px-2 py-0.5 text-xs text-slate-600 dark:bg-slate-800 dark:text-slate-300">
                      {need.category}
                    </span>
                  </div>
                  <h3 className="text-base font-semibold text-slate-900 dark:text-white">
                    {need.title}
                  </h3>
                  <p className="text-sm text-slate-600 dark:text-slate-400">{need.description}</p>
                  <p className="text-xs text-slate-500 dark:text-slate-400">
                    Requested by <strong className="font-medium text-slate-700 dark:text-slate-200">{need.requestedBy}</strong> · {need.zone} · {formatShortDate(need.createdAt)}
                  </p>
                </div>

                <div className="flex shrink-0 items-center gap-1.5">
                  {need.status !== 'resolved' && (
                    <button
                      type="button"
                      onClick={() => onQuickStatus(need, 'resolved')}
                      className="inline-flex items-center gap-1 rounded-xl border border-emerald-200 bg-emerald-50 px-3 py-1.5 text-xs font-medium text-emerald-700 hover:bg-emerald-100 dark:border-emerald-900 dark:bg-emerald-950/40 dark:text-emerald-300"
                    >
                      <CheckCircle2 className="h-3.5 w-3.5" />
                      Resolve
                    </button>
                  )}
                  <button
                    type="button"
                    onClick={() => onEditNeed(need)}
                    className="rounded-lg p-1.5 text-slate-500 hover:bg-slate-100 dark:hover:bg-slate-800"
                    title="Edit / Match"
                  >
                    <Pencil className="h-4 w-4" />
                  </button>
                  <button
                    type="button"
                    onClick={() => onDeleteNeed(need)}
                    className="rounded-lg p-1.5 text-slate-500 hover:bg-rose-50 hover:text-rose-600 dark:hover:bg-rose-950/40"
                    title="Delete need"
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                </div>
              </div>

              {(need.matchedSkillTitle || need.followUpNote) && (
                <div className="mt-4 flex flex-col gap-1.5 rounded-xl bg-slate-50 p-3 text-xs text-slate-600 dark:bg-slate-950/60 dark:text-slate-300">
                  {need.matchedSkillTitle && (
                    <p className="flex items-center gap-1.5 font-medium text-teal-700 dark:text-teal-300">
                      <Link2 className="h-3.5 w-3.5" />
                      Matched with: {need.matchedSkillTitle}
                      {need.matchedResidentName ? ` (${need.matchedResidentName})` : ''}
                    </p>
                  )}
                  {need.followUpNote && <p>Follow-up: {need.followUpNote}</p>}
                </div>
              )}
            </article>
          ))}
        </div>
      )}
    </div>
  );
}
