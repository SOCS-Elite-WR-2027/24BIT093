import { useEffect, useState } from 'react';
import { X } from 'lucide-react';
import { CATEGORIES, URGENCIES, ZONES } from '../utils/constants.js';

const EMPTY_NEED = {
  title: '',
  category: CATEGORIES[0],
  requestedBy: '',
  zone: ZONES[0],
  description: '',
  urgency: 'Medium',
  status: 'open',
  matchedSkillId: '',
  followUpNote: '',
};

export function NeedModal({ open, initialNeed, skills = [], onSave, onClose, saving }) {
  const [form, setForm] = useState(EMPTY_NEED);
  const [error, setError] = useState('');

  useEffect(() => {
    if (open) {
      if (initialNeed) {
        setForm({
          title: initialNeed.title || '',
          category: initialNeed.category || CATEGORIES[0],
          requestedBy: initialNeed.requestedBy || '',
          zone: initialNeed.zone || ZONES[0],
          description: initialNeed.description || '',
          urgency: initialNeed.urgency || 'Medium',
          status: initialNeed.status || 'open',
          matchedSkillId: initialNeed.matchedSkillId || '',
          followUpNote: initialNeed.followUpNote || '',
        });
      } else {
        setForm(EMPTY_NEED);
      }
      setError('');
    }
  }, [open, initialNeed]);

  if (!open) return null;

  const setField = (field) => (e) => setForm((prev) => ({ ...prev, [field]: e.target.value }));

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    if (form.title.trim().length < 4) return setError('Title must be at least 4 characters.');
    if (form.requestedBy.trim().length < 2) return setError('Requester name is required.');
    if (form.description.trim().length < 8) return setError('Please describe the need.');

    try {
      await onSave({
        ...form,
        matchedSkillId: form.matchedSkillId ? Number(form.matchedSkillId) : null,
      });
    } catch (err) {
      setError(err.message);
    }
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/50 p-4 backdrop-blur-xs">
      <div className="flex max-h-[90vh] w-full max-w-xl flex-col overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-2xl dark:border-slate-800 dark:bg-slate-900">
        <div className="flex items-center justify-between border-b border-slate-100 px-6 py-4 dark:border-slate-800">
          <h2 className="text-lg font-semibold text-slate-900 dark:text-white">
            {initialNeed ? 'Update Community Need' : 'Log Community Need'}
          </h2>
          <button
            type="button"
            onClick={onClose}
            className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-100 dark:hover:bg-slate-800"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <form onSubmit={handleSubmit} className="scrollbar-thin flex-1 space-y-4 overflow-y-auto px-6 py-5">
          {error && (
            <div className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-2.5 text-sm text-rose-700 dark:border-rose-900 dark:bg-rose-950/50 dark:text-rose-300">
              {error}
            </div>
          )}

          <div>
            <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
              Request Title *
            </label>
            <input
              type="text"
              value={form.title}
              onChange={setField('title')}
              placeholder="e.g., Need help assembling study table"
              className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
              required
            />
          </div>

          <div className="grid gap-4 sm:grid-cols-2">
            <div>
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Category
              </label>
              <select
                value={form.category}
                onChange={setField('category')}
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
              >
                {CATEGORIES.map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Urgency
              </label>
              <select
                value={form.urgency}
                onChange={setField('urgency')}
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
              >
                {URGENCIES.map((u) => (
                  <option key={u} value={u}>
                    {u}
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Requested By *
              </label>
              <input
                type="text"
                value={form.requestedBy}
                onChange={setField('requestedBy')}
                placeholder="Resident name"
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
                required
              />
            </div>
            <div>
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Neighbourhood Zone *
              </label>
              <input
                list="need-zones"
                value={form.zone}
                onChange={setField('zone')}
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
                required
              />
              <datalist id="need-zones">
                {ZONES.map((z) => (
                  <option key={z} value={z} />
                ))}
              </datalist>
            </div>
          </div>

          <div>
            <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
              Description *
            </label>
            <textarea
              rows={3}
              value={form.description}
              onChange={setField('description')}
              placeholder="Explain what assistance is needed and preferred timing."
              className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
              required
            />
          </div>

          <div className="grid gap-4 sm:grid-cols-2">
            <div>
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Match to Skill Record
              </label>
              <select
                value={form.matchedSkillId}
                onChange={setField('matchedSkillId')}
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
              >
                <option value="">Not matched yet</option>
                {skills.map((s) => (
                  <option key={s.id} value={s.id}>
                    {s.title} ({s.residentName})
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Status
              </label>
              <select
                value={form.status}
                onChange={setField('status')}
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
              >
                <option value="open">Open</option>
                <option value="matched">Matched</option>
                <option value="resolved">Resolved</option>
              </select>
            </div>
          </div>

          <div>
            <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
              Follow-up Note
            </label>
            <textarea
              rows={2}
              value={form.followUpNote}
              onChange={setField('followUpNote')}
              placeholder="Scheduling details, contact outcome, or resolution note..."
              className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
            />
          </div>

          <div className="flex justify-end gap-2 border-t border-slate-100 pt-4 dark:border-slate-800">
            <button
              type="button"
              onClick={onClose}
              className="rounded-xl border border-slate-200 px-4 py-2 text-sm font-medium text-slate-700 hover:bg-slate-50 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-800"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={saving}
              className="rounded-xl bg-teal-700 px-5 py-2 text-sm font-medium text-white hover:bg-teal-800 disabled:opacity-60"
            >
              {saving ? 'Saving...' : initialNeed ? 'Update Need' : 'Post Need'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
