import { useMemo, useState } from 'react';
import { Search, Plus, RotateCcw } from 'lucide-react';
import { CATEGORIES, ZONES } from '../utils/constants.js';
import { SkillCard } from '../components/SkillCard.jsx';
import { EmptyState } from '../components/EmptyState.jsx';

export function DirectoryPage({ skills, onAdd, onView, onEdit, onDelete }) {
  const [search, setSearch] = useState('');
  const [category, setCategory] = useState('All');
  const [zone, setZone] = useState('All');
  const [status, setStatus] = useState('all');
  const [availableOnly, setAvailableOnly] = useState(false);
  const [sort, setSort] = useState('newest');

  const zoneOptions = useMemo(() => {
    const dynamic = new Set([...ZONES, ...skills.map((s) => s.zone)]);
    return ['All', ...dynamic];
  }, [skills]);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    const list = skills.filter((item) => {
      if (category !== 'All' && item.category !== category) return false;
      if (zone !== 'All' && item.zone !== zone) return false;
      if (status !== 'all' && item.status !== status) return false;
      if (availableOnly && !item.isAvailable) return false;
      if (q) {
        const hay = [
          item.title,
          item.residentName,
          item.category,
          item.zone,
          item.description,
          item.availability,
          ...(item.tags || []),
        ]
          .join(' ')
          .toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });

    const sorted = [...list];
    if (sort === 'title') sorted.sort((a, b) => a.title.localeCompare(b.title));
    if (sort === 'resident') sorted.sort((a, b) => a.residentName.localeCompare(b.residentName));
    if (sort === 'oldest') sorted.sort((a, b) => new Date(a.createdAt) - new Date(b.createdAt));
    if (sort === 'newest') sorted.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
    return sorted;
  }, [skills, search, category, zone, status, availableOnly, sort]);

  const resetFilters = () => {
    setSearch('');
    setCategory('All');
    setZone('All');
    setStatus('all');
    setAvailableOnly(false);
    setSort('newest');
  };

  return (
    <div className="space-y-5">
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h2 className="text-xl font-bold text-slate-900 dark:text-white">Skill Directory</h2>
          <p className="text-sm text-slate-500 dark:text-slate-400">
            Showing {filtered.length} of {skills.length} community skill records.
          </p>
        </div>
        <button
          type="button"
          onClick={onAdd}
          className="inline-flex items-center justify-center gap-2 rounded-xl bg-teal-700 px-4 py-2.5 text-sm font-medium text-white shadow-xs transition hover:bg-teal-800"
        >
          <Plus className="h-4 w-4" />
          Add Skill Record
        </button>
      </div>

      {/* Filters bar */}
      <div className="space-y-3 rounded-2xl border border-slate-200 bg-white p-4 shadow-xs dark:border-slate-800 dark:bg-slate-900">
        <div className="relative">
          <Search className="pointer-events-none absolute top-1/2 left-3.5 h-4 w-4 -translate-y-1/2 text-slate-400" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search by skill, resident name, tag, or neighbourhood zone..."
            className="w-full rounded-xl border border-slate-200 bg-slate-50 py-2.5 pr-4 pl-10 text-sm focus:border-teal-600 focus:bg-white focus:outline-none dark:border-slate-700 dark:bg-slate-950"
          />
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <select
            value={zone}
            onChange={(e) => setZone(e.target.value)}
            className="rounded-xl border border-slate-200 bg-white px-3 py-1.5 text-xs font-medium dark:border-slate-700 dark:bg-slate-950"
          >
            {zoneOptions.map((z) => (
              <option key={z} value={z}>
                {z === 'All' ? 'All Zones' : z}
              </option>
            ))}
          </select>

          <select
            value={status}
            onChange={(e) => setStatus(e.target.value)}
            className="rounded-xl border border-slate-200 bg-white px-3 py-1.5 text-xs font-medium dark:border-slate-700 dark:bg-slate-950"
          >
            <option value="all">All Statuses</option>
            <option value="verified">Verified</option>
            <option value="pending">Pending</option>
            <option value="flagged">Flagged</option>
            <option value="archived">Archived</option>
          </select>

          <select
            value={sort}
            onChange={(e) => setSort(e.target.value)}
            className="rounded-xl border border-slate-200 bg-white px-3 py-1.5 text-xs font-medium dark:border-slate-700 dark:bg-slate-950"
          >
            <option value="newest">Newest First</option>
            <option value="oldest">Oldest First</option>
            <option value="title">Skill Title (A–Z)</option>
            <option value="resident">Resident Name (A–Z)</option>
          </select>

          <label className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 px-3 py-1.5 text-xs font-medium dark:border-slate-700">
            <input
              type="checkbox"
              checked={availableOnly}
              onChange={(e) => setAvailableOnly(e.target.checked)}
              className="rounded accent-teal-700"
            />
            Available only
          </label>

          <button
            type="button"
            onClick={resetFilters}
            className="ml-auto inline-flex items-center gap-1 rounded-xl px-2.5 py-1.5 text-xs font-medium text-slate-500 hover:bg-slate-100 hover:text-slate-800 dark:hover:bg-slate-800 dark:hover:text-slate-200"
          >
            <RotateCcw className="h-3.5 w-3.5" />
            Reset
          </button>
        </div>

        <div className="scrollbar-thin flex gap-1.5 overflow-x-auto pb-1">
          {['All', ...CATEGORIES].map((cat) => {
            const active = category === cat;
            return (
              <button
                key={cat}
                type="button"
                onClick={() => setCategory(cat)}
                className={`shrink-0 rounded-full px-3 py-1 text-xs font-medium transition ${
                  active
                    ? 'bg-teal-700 text-white'
                    : 'bg-slate-100 text-slate-600 hover:bg-slate-200 dark:bg-slate-800 dark:text-slate-300 dark:hover:bg-slate-700'
                }`}
              >
                {cat}
              </button>
            );
          })}
        </div>
      </div>

      {/* Results grid */}
      {filtered.length === 0 ? (
        <EmptyState
          title="No matching skill records"
          description="Try adjusting your search keywords or filters, or add a new community skill."
          actionLabel="Add Skill Record"
          onAction={onAdd}
        />
      ) : (
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {filtered.map((skill) => (
            <SkillCard
              key={skill.id}
              skill={skill}
              onView={onView}
              onEdit={onEdit}
              onDelete={onDelete}
            />
          ))}
        </div>
      )}
    </div>
  );
}
