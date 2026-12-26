import { Clock, MapPin, Pencil, Trash2, Eye } from 'lucide-react';
import { StatusBadge } from './StatusBadge.jsx';
import { getAvatarTone, getInitials } from '../utils/formatters.js';

export function SkillCard({ skill, onView, onEdit, onDelete }) {
  return (
    <article className="flex h-full flex-col rounded-2xl border border-slate-200 bg-white p-5 shadow-xs transition hover:border-teal-300 hover:shadow-md dark:border-slate-800 dark:bg-slate-900 dark:hover:border-teal-700">
      <div className="flex items-start justify-between gap-2">
        <span className="inline-flex items-center rounded-lg bg-teal-50 px-2.5 py-1 text-xs font-medium text-teal-800 dark:bg-teal-950/60 dark:text-teal-300">
          {skill.category}
        </span>
        <div className="flex items-center gap-1.5">
          <StatusBadge status={skill.status} />
          <span
            className={`h-2.5 w-2.5 rounded-full ${
              skill.isAvailable ? 'bg-emerald-500' : 'bg-slate-300 dark:bg-slate-600'
            }`}
            title={skill.isAvailable ? 'Available now' : 'Currently unavailable'}
          />
        </div>
      </div>

      <button
        type="button"
        onClick={() => onView(skill)}
        className="mt-3 text-left text-base font-semibold text-slate-900 transition hover:text-teal-700 dark:text-white dark:hover:text-teal-400"
      >
        {skill.title}
      </button>

      <p className="mt-1.5 line-clamp-2 text-sm text-slate-600 dark:text-slate-400">
        {skill.description}
      </p>

      <div className="mt-3 flex flex-wrap gap-1.5">
        <span className="rounded-md bg-slate-100 px-2 py-0.5 text-xs font-medium text-slate-600 dark:bg-slate-800 dark:text-slate-300">
          {skill.proficiency}
        </span>
        {(skill.tags || []).slice(0, 3).map((tag) => (
          <span
            key={tag}
            className="rounded-md border border-slate-200 px-2 py-0.5 text-xs text-slate-500 dark:border-slate-700 dark:text-slate-400"
          >
            #{tag}
          </span>
        ))}
      </div>

      <div className="mt-4 space-y-1.5 border-t border-slate-100 pt-4 text-xs text-slate-600 dark:border-slate-800 dark:text-slate-400">
        <div className="flex items-center gap-2">
          <span
            className={`inline-flex h-6 w-6 shrink-0 items-center justify-center rounded-full text-[11px] font-semibold ${getAvatarTone(
              skill.residentName
            )}`}
          >
            {getInitials(skill.residentName)}
          </span>
          <span className="truncate font-medium text-slate-800 dark:text-slate-200">
            {skill.residentName}
          </span>
        </div>
        <div className="flex items-center gap-1.5">
          <MapPin className="h-3.5 w-3.5 shrink-0 text-slate-400" />
          <span className="truncate">{skill.zone}</span>
        </div>
        <div className="flex items-center gap-1.5">
          <Clock className="h-3.5 w-3.5 shrink-0 text-slate-400" />
          <span className="truncate">{skill.availability}</span>
        </div>
      </div>

      <div className="mt-4 flex items-center justify-between gap-2 pt-2">
        <button
          type="button"
          onClick={() => onView(skill)}
          className="inline-flex items-center gap-1.5 rounded-lg px-2.5 py-1.5 text-xs font-medium text-teal-700 hover:bg-teal-50 dark:text-teal-300 dark:hover:bg-teal-950/50"
        >
          <Eye className="h-3.5 w-3.5" />
          View
        </button>
        <div className="flex items-center gap-1">
          <button
            type="button"
            onClick={() => onEdit(skill)}
            className="rounded-lg p-1.5 text-slate-500 hover:bg-slate-100 hover:text-slate-800 dark:hover:bg-slate-800 dark:hover:text-slate-200"
            title="Edit skill"
          >
            <Pencil className="h-4 w-4" />
          </button>
          <button
            type="button"
            onClick={() => onDelete(skill)}
            className="rounded-lg p-1.5 text-slate-500 hover:bg-rose-50 hover:text-rose-600 dark:hover:bg-rose-950/40 dark:hover:text-rose-400"
            title="Delete skill"
          >
            <Trash2 className="h-4 w-4" />
          </button>
        </div>
      </div>
    </article>
  );
}
