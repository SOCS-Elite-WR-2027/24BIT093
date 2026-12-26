import { useEffect, useState } from 'react';
import { X } from 'lucide-react';
import { CATEGORIES, PROFICIENCIES, ZONES } from '../utils/constants.js';

const EMPTY_FORM = {
  title: '',
  category: CATEGORIES[0],
  proficiency: 'Intermediate',
  residentName: '',
  zone: ZONES[0],
  unitOrStreet: '',
  contactInfo: '',
  availability: '',
  description: '',
  tags: '',
  isAvailable: true,
  status: 'pending',
  adminNote: '',
};

export function SkillModal({ open, initialSkill, onSave, onClose, saving }) {
  const [form, setForm] = useState(EMPTY_FORM);
  const [error, setError] = useState('');

  useEffect(() => {
    if (open) {
      if (initialSkill) {
        setForm({
          title: initialSkill.title || '',
          category: initialSkill.category || CATEGORIES[0],
          proficiency: initialSkill.proficiency || 'Intermediate',
          residentName: initialSkill.residentName || '',
          zone: initialSkill.zone || ZONES[0],
          unitOrStreet: initialSkill.unitOrStreet || '',
          contactInfo: initialSkill.contactInfo || '',
          availability: initialSkill.availability || '',
          description: initialSkill.description || '',
          tags: Array.isArray(initialSkill.tags) ? initialSkill.tags.join(', ') : '',
          isAvailable: initialSkill.isAvailable !== false,
          status: initialSkill.status || 'pending',
          adminNote: initialSkill.adminNote || '',
        });
      } else {
        setForm(EMPTY_FORM);
      }
      setError('');
    }
  }, [open, initialSkill]);

  if (!open) return null;

  const handleChange = (field) => (e) => {
    const value = e.target.type === 'checkbox' ? e.target.checked : e.target.value;
    setForm((prev) => ({ ...prev, [field]: value }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    if (form.title.trim().length < 3) return setError('Skill title must be at least 3 characters.');
    if (form.residentName.trim().length < 2) return setError('Resident name is required.');
    if (form.contactInfo.trim().length < 4) return setError('Contact details are required.');
    if (form.availability.trim().length < 3) return setError('Availability schedule is required.');
    if (form.description.trim().length < 8) return setError('Please add a brief description.');

    try {
      await onSave({
        ...form,
        tags: form.tags
          .split(',')
          .map((t) => t.trim())
          .filter(Boolean),
      });
    } catch (err) {
      setError(err.message);
    }
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/50 p-4 backdrop-blur-xs">
      <div className="flex max-h-[90vh] w-full max-w-2xl flex-col overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-2xl dark:border-slate-800 dark:bg-slate-900">
        <div className="flex items-center justify-between border-b border-slate-100 px-6 py-4 dark:border-slate-800">
          <div>
            <h2 className="text-lg font-semibold text-slate-900 dark:text-white">
              {initialSkill ? 'Edit Skill Record' : 'Add Community Skill'}
            </h2>
            <p className="text-xs text-slate-500 dark:text-slate-400">
              Document a neighbour&apos;s skill, availability, and contact information.
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-100 hover:text-slate-600 dark:hover:bg-slate-800"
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

          <div className="grid gap-4 sm:grid-cols-2">
            <div className="sm:col-span-2">
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Skill Title *
              </label>
              <input
                type="text"
                value={form.title}
                onChange={handleChange('title')}
                placeholder="e.g., Basic Bicycle Repair & Tune-up"
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
                required
              />
            </div>

            <div>
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Category
              </label>
              <select
                value={form.category}
                onChange={handleChange('category')}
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
                Proficiency Level
              </label>
              <select
                value={form.proficiency}
                onChange={handleChange('proficiency')}
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
              >
                {PROFICIENCIES.map((p) => (
                  <option key={p} value={p}>
                    {p}
                  </option>
                ))}
              </select>
            </div>

            <div>
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Resident Name *
              </label>
              <input
                type="text"
                value={form.residentName}
                onChange={handleChange('residentName')}
                placeholder="e.g., Aarav Patel"
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
                required
              />
            </div>

            <div>
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Neighbourhood Zone *
              </label>
              <input
                list="zone-options"
                value={form.zone}
                onChange={handleChange('zone')}
                placeholder="Block / Street"
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
                required
              />
              <datalist id="zone-options">
                {ZONES.map((z) => (
                  <option key={z} value={z} />
                ))}
              </datalist>
            </div>

            <div>
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Unit / House (optional)
              </label>
              <input
                type="text"
                value={form.unitOrStreet}
                onChange={handleChange('unitOrStreet')}
                placeholder="e.g., Apt 305"
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
              />
            </div>

            <div>
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Contact Information *
              </label>
              <input
                type="text"
                value={form.contactInfo}
                onChange={handleChange('contactInfo')}
                placeholder="Email or phone number"
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
                required
              />
            </div>

            <div className="sm:col-span-2">
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Availability Schedule *
              </label>
              <input
                type="text"
                value={form.availability}
                onChange={handleChange('availability')}
                placeholder="e.g., Weekdays after 6 PM & Saturday mornings"
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
                required
              />
            </div>

            <div className="sm:col-span-2">
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Description *
              </label>
              <textarea
                rows={3}
                value={form.description}
                onChange={handleChange('description')}
                placeholder="Describe what help you can offer, tools available, or notes."
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
                required
              />
            </div>

            <div className="sm:col-span-2">
              <label className="mb-1 block text-xs font-medium text-slate-700 dark:text-slate-300">
                Tags (comma-separated)
              </label>
              <input
                type="text"
                value={form.tags}
                onChange={handleChange('tags')}
                placeholder="repair, tools, weekend"
                className="w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm focus:border-teal-600 focus:outline-none dark:border-slate-700 dark:bg-slate-950"
              />
            </div>

            <label className="flex items-center gap-2.5 rounded-xl border border-slate-200 px-3.5 py-2.5 text-sm dark:border-slate-700 sm:col-span-2">
              <input
                type="checkbox"
                checked={form.isAvailable}
                onChange={handleChange('isAvailable')}
                className="h-4 w-4 rounded accent-teal-700"
              />
              <span>Currently available to take neighbourhood requests</span>
            </label>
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
              className="rounded-xl bg-teal-700 px-5 py-2 text-sm font-medium text-white transition hover:bg-teal-800 disabled:opacity-60"
            >
              {saving ? 'Saving...' : initialSkill ? 'Save Changes' : 'Add Skill Record'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
