import { X, MapPin, Phone, Clock } from 'lucide-react';
import { StatusBadge } from './StatusBadge.jsx';
import { getAvatarTone, getInitials } from '../utils/formatters.js';

export function ResidentModal({ resident, onClose, onSelectSkill }) {
  if (!resident) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/50 p-4 backdrop-blur-xs">
      <div className="flex max-h-[88vh] w-full max-w-xl flex-col overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-2xl dark:border-slate-800 dark:bg-slate-900">
        <div className="flex items-start justify-between gap-3 border-b border-slate-100 px-6 py-4 dark:border-slate-800">
          <div className="flex items-center gap-3">
            <span
              className={`flex h-12 w-12 items-center justify-center rounded-full text-base font-bold ${getAvatarTone(
                resident.name
              )}`}
            >
              {getInitials(resident.name)}
            </span>
            <div>
              <h2 className="text-lg font-bold text-slate-900 dark:text-white">{resident.name}</h2>
              <p className="flex items-center gap-1 text-xs text-slate-500 dark:text-slate-400">
                <MapPin className="h-3.5 w-3.5" />
                {resident.zone}
                {resident.unitOrStreet ? ` · ${resident.unitOrStreet}` : ''}
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-100 dark:hover:bg-slate-800"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <div className="scrollbar-thin flex-1 space-y-4 overflow-y-auto px-6 py-5">
          {resident.bio && (
            <p className="text-sm text-slate-600 dark:text-slate-300">{resident.bio}</p>
          )}
          <div className="flex items-center gap-2 rounded-xl bg-slate-50 px-3.5 py-2.5 text-xs text-slate-700 dark:bg-slate-950/60 dark:text-slate-300">
            <Phone className="h-4 w-4 text-teal-600" />
            <span>{resident.contactInfo}</span>
          </div>

          <div>
            <h3 className="mb-2.5 text-xs font-semibold uppercase tracking-wide text-slate-500 dark:text-slate-400">
              Skills Offered ({resident.skills.length})
            </h3>
            <div className="space-y-2.5">
              {resident.skills.map((skill) => (
                <button
                  key={skill.id}
                  type="button"
                  onClick={() => {
                    onClose();
                    onSelectSkill(skill);
                  }}
                  className="w-full rounded-xl border border-slate-200 p-3.5 text-left transition hover:border-teal-400 hover:bg-teal-50/40 dark:border-slate-800 dark:hover:border-teal-700 dark:hover:bg-teal-950/20"
                >
                  <div className="flex items-start justify-between gap-2">
                    <p className="font-semibold text-slate-900 dark:text-white">{skill.title}</p>
                    <StatusBadge status={skill.status} />
                  </div>
                  <p className="mt-1 text-xs text-slate-500 dark:text-slate-400">{skill.category} · {skill.proficiency}</p>
                  <p className="mt-1.5 flex items-center gap-1.5 text-xs text-slate-600 dark:text-slate-400">
                    <Clock className="h-3.5 w-3.5" />
                    {skill.availability}
                  </p>
                </button>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
