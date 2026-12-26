import { useMemo, useState } from 'react';
import {
  CheckCircle2,
  Flag,
  Archive,
  Trash2,
  RotateCcw,
  ShieldCheck,
  Pencil,
} from 'lucide-react';
import { StatusBadge } from '../components/StatusBadge.jsx';
import { EmptyState } from '../components/EmptyState.jsx';

export function AdminPage({
  skills,
  dbState,
  onUpdateStatus,
  onEdit,
  onDelete,
  onResetDemo,
}) {
  const [queueFilter, setQueueFilter] = useState('all');

  const isMysql = dbState?.mode === 'mysql' && dbState?.connected;

  const counts = useMemo(
    () => ({
      all: skills.length,
      pending: skills.filter((s) => s.status === 'pending').length,
      flagged: skills.filter((s) => s.status === 'flagged').length,
      verified: skills.filter((s) => s.status === 'verified').length,
      archived: skills.filter((s) => s.status === 'archived').length,
    }),
    [skills]
  );

  const visible = useMemo(() => {
    if (queueFilter === 'all') return skills;
    return skills.filter((s) => s.status === queueFilter);
  }, [skills, queueFilter]);

  return (
    <div className="space-y-5">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h2 className="flex items-center gap-2 text-xl font-bold text-slate-900 dark:text-white">
            <ShieldCheck className="h-5 w-5 text-teal-700 dark:text-teal-400" />
            Administrator Console
          </h2>
          <p className="text-sm text-slate-500 dark:text-slate-400">
            Verify pending submissions, flag incomplete listings, archive old records, or delete entries.
          </p>
        </div>

        {!isMysql && (
          <button
            type="button"
            onClick={onResetDemo}
            className="inline-flex items-center justify-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3.5 py-2 text-xs font-medium text-slate-700 hover:bg-slate-50 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-200"
          >
            <RotateCcw className="h-3.5 w-3.5" />
            Reset Demo Data
          </button>
        )}
      </div>

      {/* Filter pills */}
      <div className="flex flex-wrap gap-2">
        {[
          ['all', 'All Records'],
          ['pending', 'Pending'],
          ['flagged', 'Flagged'],
          ['verified', 'Verified'],
          ['archived', 'Archived'],
        ].map(([key, label]) => {
          const active = queueFilter === key;
          return (
            <button
              key={key}
              type="button"
              onClick={() => setQueueFilter(key)}
              className={`rounded-full px-3.5 py-1.5 text-xs font-medium transition ${
                active
                  ? 'bg-teal-700 text-white'
                  : 'bg-white text-slate-600 ring-1 ring-slate-200 hover:bg-slate-50 dark:bg-slate-900 dark:text-slate-300 dark:ring-slate-800'
              }`}
            >
              {label} ({counts[key]})
            </button>
          );
        })}
      </div>

      {visible.length === 0 ? (
        <EmptyState
          icon={ShieldCheck}
          title="Moderation queue is clear"
          description="No skill records currently match this status filter."
        />
      ) : (
        <div className="overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-xs dark:border-slate-800 dark:bg-slate-900">
          <div className="overflow-x-auto">
            <table className="w-full min-w-[720px] text-left text-sm">
              <thead className="border-b border-slate-100 bg-slate-50 text-xs font-semibold uppercase tracking-wide text-slate-500 dark:border-slate-800 dark:bg-slate-950/60 dark:text-slate-400">
                <tr>
                  <th className="px-4 py-3">Skill Record</th>
                  <th className="px-4 py-3">Resident / Zone</th>
                  <th className="px-4 py-3">Status</th>
                  <th className="px-4 py-3">Availability</th>
                  <th className="px-4 py-3 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100 dark:divide-slate-800">
                {visible.map((skill) => (
                  <tr key={skill.id} className="hover:bg-slate-50/60 dark:hover:bg-slate-800/30">
                    <td className="px-4 py-3.5">
                      <p className="font-semibold text-slate-900 dark:text-white">{skill.title}</p>
                      <p className="text-xs text-slate-500 dark:text-slate-400">{skill.category} · {skill.proficiency}</p>
                      {skill.adminNote && (
                        <p className="mt-1 text-xs text-amber-700 dark:text-amber-300">
                          Note: {skill.adminNote}
                        </p>
                      )}
                    </td>
                    <td className="px-4 py-3.5">
                      <p className="font-medium text-slate-800 dark:text-slate-200">{skill.residentName}</p>
                      <p className="text-xs text-slate-500 dark:text-slate-400">{skill.zone}</p>
                    </td>
                    <td className="px-4 py-3.5">
                      <StatusBadge status={skill.status} />
                    </td>
                    <td className="px-4 py-3.5">
                      <button
                        type="button"
                        onClick={() => onUpdateStatus(skill, { isAvailable: !skill.isAvailable })}
                        className={`rounded-full px-2.5 py-1 text-xs font-medium ${
                          skill.isAvailable
                            ? 'bg-emerald-50 text-emerald-700 dark:bg-emerald-950/60 dark:text-emerald-300'
                            : 'bg-slate-100 text-slate-600 dark:bg-slate-800 dark:text-slate-300'
                        }`}
                      >
                        {skill.isAvailable ? 'Available' : 'Paused'}
                      </button>
                    </td>
                    <td className="px-4 py-3.5">
                      <div className="flex items-center justify-end gap-1">
                        {skill.status !== 'verified' && (
                          <button
                            type="button"
                            onClick={() =>
                              onUpdateStatus(skill, {
                                status: 'verified',
                                adminNote: 'Verified by administrator.',
                              })
                            }
                            className="rounded-lg p-1.5 text-emerald-600 hover:bg-emerald-50 dark:hover:bg-emerald-950/40"
                            title="Approve & verify"
                          >
                            <CheckCircle2 className="h-4 w-4" />
                          </button>
                        )}
                        {skill.status !== 'flagged' && (
                          <button
                            type="button"
                            onClick={() =>
                              onUpdateStatus(skill, {
                                status: 'flagged',
                                adminNote: 'Flagged for follow-up review.',
                              })
                            }
                            className="rounded-lg p-1.5 text-amber-600 hover:bg-amber-50 dark:hover:bg-amber-950/40"
                            title="Flag for review"
                          >
                            <Flag className="h-4 w-4" />
                          </button>
                        )}
                        {skill.status !== 'archived' && (
                          <button
                            type="button"
                            onClick={() =>
                              onUpdateStatus(skill, {
                                status: 'archived',
                                isAvailable: false,
                              })
                            }
                            className="rounded-lg p-1.5 text-slate-500 hover:bg-slate-100 dark:hover:bg-slate-800"
                            title="Archive record"
                          >
                            <Archive className="h-4 w-4" />
                          </button>
                        )}
                        <button
                          type="button"
                          onClick={() => onEdit(skill)}
                          className="rounded-lg p-1.5 text-slate-500 hover:bg-slate-100 dark:hover:bg-slate-800"
                          title="Edit record"
                        >
                          <Pencil className="h-4 w-4" />
                        </button>
                        <button
                          type="button"
                          onClick={() => onDelete(skill)}
                          className="rounded-lg p-1.5 text-rose-600 hover:bg-rose-50 dark:hover:bg-rose-950/40"
                          title="Delete record"
                        >
                          <Trash2 className="h-4 w-4" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </div>
  );
}
