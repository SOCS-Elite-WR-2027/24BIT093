import { useMemo, useState } from 'react';
import { Search, MapPin, Phone, Users } from 'lucide-react';
import { CATEGORIES, ZONES } from '../utils/constants.js';
import { getAvatarTone, getInitials } from '../utils/formatters.js';
import { EmptyState } from '../components/EmptyState.jsx';

export function DiscoverPage({ residents, onSelectResident }) {
  const [search, setSearch] = useState('');
  const [category, setCategory] = useState('All');
  const [zone, setZone] = useState('All');

  const zoneOptions = useMemo(() => {
    const all = new Set([...ZONES, ...residents.map((r) => r.zone)]);
    return ['All', ...all];
  }, [residents]);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return residents.filter((r) => {
      if (zone !== 'All' && r.zone !== zone) return false;
      if (category !== 'All' && !(r.categories || []).includes(category)) return false;
      if (q) {
        const hay = [
          r.name,
          r.zone,
          r.bio,
          ...(r.skills || []).map((s) => `${s.title} ${s.category} ${(s.tags || []).join(' ')}`),
        ]
          .join(' ')
          .toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });
  }, [residents, search, category, zone]);

  return (
    <div className="space-y-5">
      <div>
        <h2 className="text-xl font-bold text-slate-900 dark:text-white">Discover Residents</h2>
        <p className="text-sm text-slate-500 dark:text-slate-400">
          Find neighbours grouped by their skills, availability, and block.
        </p>
      </div>

      <div className="grid gap-3 rounded-2xl border border-slate-200 bg-white p-4 shadow-xs dark:border-slate-800 dark:bg-slate-900 sm:grid-cols-3">
        <div className="relative sm:col-span-1">
          <Search className="pointer-events-none absolute top-1/2 left-3.5 h-4 w-4 -translate-y-1/2 text-slate-400" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Search person or skill..."
            className="w-full rounded-xl border border-slate-200 bg-slate-50 py-2 pr-3 pl-9 text-sm focus:border-teal-600 focus:bg-white focus:outline-none dark:border-slate-700 dark:bg-slate-950"
          />
        </div>
        <select
          value={category}
          onChange={(e) => setCategory(e.target.value)}
          className="rounded-xl border border-slate-200 bg-white px-3 py-2 text-sm dark:border-slate-700 dark:bg-slate-950"
        >
          <option value="All">All Skill Categories</option>
          {CATEGORIES.map((c) => (
            <option key={c} value={c}>
              {c}
            </option>
          ))}
        </select>
        <select
          value={zone}
          onChange={(e) => setZone(e.target.value)}
          className="rounded-xl border border-slate-200 bg-white px-3 py-2 text-sm dark:border-slate-700 dark:bg-slate-950"
        >
          {zoneOptions.map((z) => (
            <option key={z} value={z}>
              {z === 'All' ? 'All Zones' : z}
            </option>
          ))}
        </select>
      </div>

      {filtered.length === 0 ? (
        <EmptyState
          icon={Users}
          title="No residents match this filter"
          description="Try another skill category, zone, or search term."
        />
      ) : (
        <div className="grid gap-4 md:grid-cols-2">
          {filtered.map((resident) => (
            <article
              key={resident.id}
              onClick={() => onSelectResident(resident)}
              className="cursor-pointer rounded-2xl border border-slate-200 bg-white p-5 shadow-xs transition hover:border-teal-400 hover:shadow-md dark:border-slate-800 dark:bg-slate-900 dark:hover:border-teal-700"
            >
              <div className="flex items-start justify-between gap-3">
                <div className="flex items-center gap-3">
                  <span
                    className={`flex h-12 w-12 shrink-0 items-center justify-center rounded-full text-sm font-bold ${getAvatarTone(
                      resident.name
                    )}`}
                  >
                    {getInitials(resident.name)}
                  </span>
                  <div>
                    <h3 className="font-semibold text-slate-900 dark:text-white">{resident.name}</h3>
                    <p className="flex items-center gap-1 text-xs text-slate-500 dark:text-slate-400">
                      <MapPin className="h-3.5 w-3.5" />
                      {resident.zone}
                      {resident.unitOrStreet ? ` · ${resident.unitOrStreet}` : ''}
                    </p>
                  </div>
                </div>
                <span className="rounded-full bg-teal-50 px-2.5 py-1 text-xs font-semibold text-teal-800 dark:bg-teal-950/60 dark:text-teal-300">
                  {resident.skillCount} {resident.skillCount === 1 ? 'skill' : 'skills'}
                </span>
              </div>

              {resident.bio && (
                <p className="mt-3 line-clamp-2 text-sm text-slate-600 dark:text-slate-400">
                  {resident.bio}
                </p>
              )}

              <div className="mt-3 flex flex-wrap gap-1.5">
                {resident.skills.map((skill) => (
                  <span
                    key={skill.id}
                    className="rounded-lg border border-slate-200 bg-slate-50 px-2.5 py-1 text-xs font-medium text-slate-700 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-200"
                  >
                    {skill.title}
                  </span>
                ))}
              </div>

              <div className="mt-4 flex items-center justify-between border-t border-slate-100 pt-3 text-xs text-slate-500 dark:border-slate-800 dark:text-slate-400">
                <span className="flex items-center gap-1.5 truncate">
                  <Phone className="h-3.5 w-3.5 shrink-0" />
                  <span className="truncate">{resident.contactInfo}</span>
                </span>
                <span className="ml-2 shrink-0 font-medium text-teal-700 dark:text-teal-400">
                  View profile
                </span>
              </div>
            </article>
          ))}
        </div>
      )}
    </div>
  );
}
