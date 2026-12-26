import {
  BookOpen,
  Users,
  CheckCircle2,
  Clock,
  FileText,
  ArrowRight,
  MapPin,
  HandHelping,
} from 'lucide-react';
import { MetricCard } from '../components/MetricCard.jsx';
import { StatusBadge } from '../components/StatusBadge.jsx';
import { formatShortDate } from '../utils/formatters.js';

export function DashboardPage({ summary, onExportReport, onNavigate, onViewSkill }) {
  if (!summary) {
    return (
      <div className="rounded-2xl border border-slate-200 bg-white p-10 text-center text-sm text-slate-500 dark:border-slate-800 dark:bg-slate-900">
        Loading community skill directory summary...
      </div>
    );
  }

  const { totals, byCategory = [], byZone = [], recentSkills = [], openNeedsPreview = [] } = summary;
  const maxCategory = Math.max(...byCategory.map((c) => c.count), 1);
  const maxZone = Math.max(...byZone.map((z) => z.count), 1);

  return (
    <div className="space-y-6">
      {/* Hero banner */}
      <section className="flex flex-col justify-between gap-4 rounded-2xl bg-gradient-to-br from-teal-700 to-teal-900 p-6 text-white shadow-sm sm:flex-row sm:items-center">
        <div>
          <p className="text-xs font-medium uppercase tracking-wider text-teal-200">
            Local Community Skill Directory
          </p>
          <h2 className="mt-1 text-2xl font-bold tracking-tight">Welcome to Skillora</h2>
          <p className="mt-1 max-w-xl text-sm text-teal-100">
            Discover neighbours ready to help, maintain verified community records, and follow up on
            shared neighbourhood needs.
          </p>
        </div>
        <button
          type="button"
          onClick={onExportReport}
          className="inline-flex shrink-0 items-center justify-center gap-2 rounded-xl bg-white px-4 py-2.5 text-sm font-semibold text-teal-800 shadow-xs transition hover:bg-teal-50"
        >
          <FileText className="h-4 w-4" />
          Get Summary Report
        </button>
      </section>

      {/* KPI cards */}
      <section className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <MetricCard
          label="Active Skills"
          value={totals.totalSkills}
          hint={`${totals.verifiedCount} verified records`}
          icon={BookOpen}
          tone="teal"
        />
        <MetricCard
          label="Residents Listed"
          value={totals.uniqueResidents}
          hint={`Across ${byZone.length} zones`}
          icon={Users}
          tone="sky"
        />
        <MetricCard
          label="Available Now"
          value={totals.availableNow}
          hint="Ready for neighbourhood help"
          icon={CheckCircle2}
          tone="emerald"
        />
        <MetricCard
          label="Pending Review"
          value={totals.pendingCount}
          hint={`${totals.flaggedCount} flagged · ${totals.openNeeds} open needs`}
          icon={Clock}
          tone="amber"
        />
      </section>

      {/* Breakdown charts */}
      <section className="grid gap-6 lg:grid-cols-2">
        <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-xs dark:border-slate-800 dark:bg-slate-900">
          <div className="flex items-center justify-between">
            <h3 className="text-base font-semibold text-slate-900 dark:text-white">
              Skills by Category
            </h3>
            <button
              type="button"
              onClick={() => onNavigate('directory')}
              className="inline-flex items-center gap-1 text-xs font-medium text-teal-700 hover:underline dark:text-teal-400"
            >
              Browse all <ArrowRight className="h-3.5 w-3.5" />
            </button>
          </div>

          <div className="mt-5 space-y-3.5">
            {byCategory.map(({ category, count }) => (
              <div key={category}>
                <div className="mb-1 flex justify-between text-xs font-medium">
                  <span className="text-slate-700 dark:text-slate-300">{category}</span>
                  <span className="text-slate-500 dark:text-slate-400">{count}</span>
                </div>
                <div className="h-2.5 overflow-hidden rounded-full bg-slate-100 dark:bg-slate-800">
                  <div
                    className="h-full rounded-full bg-teal-600 transition-all"
                    style={{ width: `${Math.round((count / maxCategory) * 100)}%` }}
                  />
                </div>
              </div>
            ))}
          </div>
        </div>

        <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-xs dark:border-slate-800 dark:bg-slate-900">
          <div className="flex items-center justify-between">
            <h3 className="text-base font-semibold text-slate-900 dark:text-white">
              Coverage by Zone
            </h3>
            <button
              type="button"
              onClick={() => onNavigate('discover')}
              className="inline-flex items-center gap-1 text-xs font-medium text-teal-700 hover:underline dark:text-teal-400"
            >
              Discover people <ArrowRight className="h-3.5 w-3.5" />
            </button>
          </div>

          <div className="mt-5 space-y-3.5">
            {byZone.map(({ zone, count }) => (
              <div key={zone}>
                <div className="mb-1 flex justify-between text-xs font-medium">
                  <span className="flex items-center gap-1.5 text-slate-700 dark:text-slate-300">
                    <MapPin className="h-3.5 w-3.5 text-slate-400" />
                    {zone}
                  </span>
                  <span className="text-slate-500 dark:text-slate-400">{count}</span>
                </div>
                <div className="h-2.5 overflow-hidden rounded-full bg-slate-100 dark:bg-slate-800">
                  <div
                    className="h-full rounded-full bg-amber-500 transition-all"
                    style={{ width: `${Math.round((count / maxZone) * 100)}%` }}
                  />
                </div>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Recent & Needs */}
      <section className="grid gap-6 lg:grid-cols-2">
        <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-xs dark:border-slate-800 dark:bg-slate-900">
          <h3 className="text-base font-semibold text-slate-900 dark:text-white">
            Recently Added Skills
          </h3>
          <div className="mt-4 divide-y divide-slate-100 dark:divide-slate-800">
            {recentSkills.map((skill) => (
              <button
                key={skill.id}
                type="button"
                onClick={() => onViewSkill(skill)}
                className="flex w-full items-center justify-between gap-3 py-3 text-left transition hover:opacity-80"
              >
                <div className="min-w-0">
                  <p className="truncate text-sm font-medium text-slate-900 dark:text-white">
                    {skill.title}
                  </p>
                  <p className="truncate text-xs text-slate-500 dark:text-slate-400">
                    {skill.residentName} · {skill.category} · {formatShortDate(skill.createdAt)}
                  </p>
                </div>
                <StatusBadge status={skill.status} />
              </button>
            ))}
          </div>
        </div>

        <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-xs dark:border-slate-800 dark:bg-slate-900">
          <div className="flex items-center justify-between">
            <h3 className="flex items-center gap-2 text-base font-semibold text-slate-900 dark:text-white">
              <HandHelping className="h-4.5 w-4.5 text-teal-600" />
              Active Community Needs
            </h3>
            <button
              type="button"
              onClick={() => onNavigate('needs')}
              className="text-xs font-medium text-teal-700 hover:underline dark:text-teal-400"
            >
              Follow up
            </button>
          </div>
          <div className="mt-4 divide-y divide-slate-100 dark:divide-slate-800">
            {openNeedsPreview.length === 0 ? (
              <p className="py-6 text-center text-sm text-slate-500">All community needs are resolved!</p>
            ) : (
              openNeedsPreview.map((need) => (
                <div key={need.id} className="flex items-center justify-between gap-3 py-3">
                  <div className="min-w-0">
                    <p className="truncate text-sm font-medium text-slate-900 dark:text-white">
                      {need.title}
                    </p>
                    <p className="truncate text-xs text-slate-500 dark:text-slate-400">
                      {need.requestedBy} · {need.zone}
                    </p>
                  </div>
                  <StatusBadge status={need.status} type="need" />
                </div>
              ))
            )}
          </div>
        </div>
      </section>
    </div>
  );
}
