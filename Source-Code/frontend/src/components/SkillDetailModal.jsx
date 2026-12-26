import { X, MapPin, Clock, Phone, Award, Pencil, Trash2, Shield } from 'lucide-react';
import { StatusBadge } from './StatusBadge.jsx';
import { formatShortDate, getAvatarTone, getInitials } from '../utils/formatters.js';

export function SkillDetailModal({ skill, onClose, onEdit, onDelete }) {
  if (!skill) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/50 p-4 backdrop-blur-xs">
      <div className="w-full max-w-xl overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-2xl dark:border-slate-800 dark:bg-slate-900">
        <div className="flex items-start justify-between gap-3 border-b border-slate-100 px-6 py-4 dark:border-slate-800">
          <div>
            <div className="flex flex-wrap items-center gap-2">
              <span className="rounded-lg bg-teal-50 px-2.5 py-0.5 text-xs font-medium text-teal-800 dark:bg-teal-950/60 dark:text-teal-300">
                {skill.category}
              </span>
              <StatusBadge status={skill.status} />
              <span
                className={`rounded-full px-2.5 py-0.5 text-xs font-medium ${
                  skill.isAvailable
                    ? 'bg-emerald-50 text-emerald-700 dark:bg-emerald-950/60 dark:text-emerald-300'
                    : 'bg-slate-100 text-slate-600 dark:bg-slate-800 dark:text-slate-300'
                }`}
              >
                {skill.isAvailable ? 'Available' : 'Unavailable'}
              </span>
            </div>
            <h2 className="mt-2 text-xl font-bold text-slate-900 dark:text-white">{skill.title}</h2>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-100 dark:hover:bg-slate-800"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <div className="space-y-5 px-6 py-5 text-sm">
          <p className="leading-relaxed text-slate-600 dark:text-slate-300">{skill.description}</p>

          <div className="rounded-2xl border border-slate-200 bg-slate-50 p-4 dark:border-slate-800 dark:bg-slate-950/60">
            <div className="flex items-center gap-3">
              <span
                className={`flex h-11 w-11 items-center justify-center rounded-full text-sm font-bold ${getAvatarTone(
                  skill.residentName
                )}`}
              >
                {getInitials(skill.residentName)}
              </span>
              <div>
                <p className="font-semibold text-slate-900 dark:text-white">{skill.residentName}</p>
                <p className="text-xs text-slate-500 dark:text-slate-400">
                  {skill.zone}
                  {skill.unitOrStreet ? ` · ${skill.unitOrStreet}` : ''}
                </p>
              </div>
            </div>

            <div className="mt-4 grid gap-2.5 text-xs text-slate-600 dark:text-slate-300 sm:grid-cols-2">
              <div className="flex items-center gap-2">
                <Award className="h-4 w-4 text-teal-600" />
                <span>{skill.proficiency}</span>
              </div>
              <div className="flex items-center gap-2">
                <Clock className="h-4 w-4 text-teal-600" />
                <span>{skill.availability}</span>
              </div>
              <div className="flex items-center gap-2 sm:col-span-2">
                <Phone className="h-4 w-4 text-teal-600" />
                <span>{skill.contactInfo}</span>
              </div>
              <div className="flex items-center gap-2 sm:col-span-2">
                <MapPin className="h-4 w-4 text-teal-600" />
                <span>Updated {formatShortDate(skill.updatedAt)}</span>
              </div>
            </div>
          </div>

          {(skill.tags || []).length > 0 && (
            <div className="flex flex-wrap gap-1.5">
              {skill.tags.map((tag) => (
                <span
                  key={tag}
                  className="rounded-lg border border-slate-200 px-2.5 py-1 text-xs text-slate-600 dark:border-slate-700 dark:text-slate-300"
                >
                  #{tag}
                </span>
              ))}
            </div>
          )}

          {skill.adminNote && (
            <div className="flex items-start gap-2 rounded-xl border border-amber-200 bg-amber-50 p-3 text-xs text-amber-800 dark:border-amber-900 dark:bg-amber-950/40 dark:text-amber-300">
              <Shield className="mt-0.5 h-4 w-4 shrink-0" />
              <div>
                <p className="font-semibold">Admin Note</p>
                <p>{skill.adminNote}</p>
              </div>
            </div>
          )}
        </div>

        <div className="flex items-center justify-between border-t border-slate-100 px-6 py-4 dark:border-slate-800">
          <button
            type="button"
            onClick={() => onDelete(skill)}
            className="inline-flex items-center gap-1.5 rounded-xl px-3.5 py-2 text-sm font-medium text-rose-600 hover:bg-rose-50 dark:text-rose-400 dark:hover:bg-rose-950/40"
          >
            <Trash2 className="h-4 w-4" />
            Delete
          </button>
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={onClose}
              className="rounded-xl border border-slate-200 px-4 py-2 text-sm font-medium text-slate-700 hover:bg-slate-50 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-800"
            >
              Close
            </button>
            <button
              type="button"
              onClick={() => onEdit(skill)}
              className="inline-flex items-center gap-1.5 rounded-xl bg-teal-700 px-4 py-2 text-sm font-medium text-white hover:bg-teal-800"
            >
              <Pencil className="h-4 w-4" />
              Edit
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
