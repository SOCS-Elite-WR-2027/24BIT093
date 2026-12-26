import {
  LayoutDashboard,
  BookOpen,
  Users,
  HandHelping,
  ShieldCheck,
  Sun,
  Moon,
  Plus,
  Database,
  AlertTriangle,
  Compass,
} from 'lucide-react';

const NAV_ITEMS = [
  { id: 'summary', label: 'Summary', icon: LayoutDashboard },
  { id: 'directory', label: 'Directory', icon: BookOpen },
  { id: 'discover', label: 'Discover', icon: Users },
  { id: 'needs', label: 'Needs', icon: HandHelping },
  { id: 'admin', label: 'Admin', icon: ShieldCheck },
];

export function Layout({
  activeTab,
  onSelectTab,
  darkMode,
  onToggleDark,
  dbState,
  pendingCount,
  onAddSkill,
  children,
}) {
  const isMysql = dbState?.mode === 'mysql' && dbState?.connected;

  return (
    <div className="min-h-screen bg-slate-50 text-slate-900 dark:bg-slate-950 dark:text-slate-100">
      {/* Desktop sidebar */}
      <aside className="fixed inset-y-0 left-0 z-30 hidden w-64 flex-col border-r border-slate-200 bg-white dark:border-slate-800 dark:bg-slate-900 md:flex">
        <div className="flex items-center gap-3 border-b border-slate-100 px-6 py-5 dark:border-slate-800">
          <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-teal-700 text-white shadow-sm">
            <Compass className="h-5 w-5" />
          </div>
          <div>
            <p className="text-lg font-bold tracking-tight text-slate-900 dark:text-white">Skillora</p>
            <p className="text-xs text-slate-500 dark:text-slate-400">Community Directory</p>
          </div>
        </div>

        <nav className="flex-1 space-y-1 p-4">
          {NAV_ITEMS.map(({ id, label, icon: Icon }) => {
            const active = activeTab === id;
            return (
              <button
                key={id}
                type="button"
                onClick={() => onSelectTab(id)}
                className={`flex w-full items-center justify-between rounded-xl px-3.5 py-2.5 text-sm font-medium transition ${
                  active
                    ? 'bg-teal-50 text-teal-800 dark:bg-teal-950/70 dark:text-teal-300'
                    : 'text-slate-600 hover:bg-slate-100 hover:text-slate-900 dark:text-slate-400 dark:hover:bg-slate-800 dark:hover:text-white'
                }`}
              >
                <span className="flex items-center gap-3">
                  <Icon className="h-4.5 w-4.5" />
                  {label}
                </span>
                {id === 'admin' && pendingCount > 0 && (
                  <span className="rounded-full bg-amber-100 px-2 py-0.5 text-xs font-semibold text-amber-800 dark:bg-amber-950 dark:text-amber-300">
                    {pendingCount}
                  </span>
                )}
              </button>
            );
          })}
        </nav>

        <div className="border-t border-slate-100 p-4 dark:border-slate-800">
          <div
            className={`rounded-xl border p-3 text-xs ${
              isMysql
                ? 'border-emerald-200 bg-emerald-50 text-emerald-800 dark:border-emerald-900 dark:bg-emerald-950/40 dark:text-emerald-300'
                : 'border-amber-200 bg-amber-50 text-amber-800 dark:border-amber-900 dark:bg-amber-950/40 dark:text-amber-300'
            }`}
          >
            <div className="flex items-center gap-2 font-semibold">
              {isMysql ? <Database className="h-3.5 w-3.5" /> : <AlertTriangle className="h-3.5 w-3.5" />}
              <span>{isMysql ? 'MySQL Connected' : 'Demo Memory Mode'}</span>
            </div>
            <p className="mt-1 opacity-85">
              {isMysql
                ? 'Records persist to your MySQL database.'
                : 'Start MySQL & configure backend/.env for persistent storage.'}
            </p>
          </div>
        </div>
      </aside>

      {/* Main area */}
      <div className="flex min-h-screen flex-col md:pl-64">
        <header className="sticky top-0 z-20 flex items-center justify-between gap-3 border-b border-slate-200 bg-white/90 px-4 py-3.5 backdrop-blur-md dark:border-slate-800 dark:bg-slate-900/90 md:px-8">
          <div className="flex items-center gap-2.5 md:hidden">
            <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-teal-700 text-white">
              <Compass className="h-4 w-4" />
            </div>
            <span className="text-base font-bold">Skillora</span>
          </div>

          <div className="hidden md:block">
            <h1 className="text-lg font-semibold text-slate-900 dark:text-white">
              {NAV_ITEMS.find((n) => n.id === activeTab)?.label || 'Skillora'}
            </h1>
          </div>

          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={onAddSkill}
              className="inline-flex items-center gap-1.5 rounded-xl bg-teal-700 px-3.5 py-2 text-sm font-medium text-white shadow-xs transition hover:bg-teal-800"
            >
              <Plus className="h-4 w-4" />
              <span className="hidden sm:inline">Add Skill</span>
            </button>
            <button
              type="button"
              onClick={onToggleDark}
              className="flex h-9 w-9 items-center justify-center rounded-xl border border-slate-200 bg-white text-slate-600 transition hover:bg-slate-50 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-300 dark:hover:bg-slate-700"
              aria-label="Toggle color theme"
              title={darkMode ? 'Switch to light mode' : 'Switch to dark mode'}
            >
              {darkMode ? <Sun className="h-4 w-4" /> : <Moon className="h-4 w-4" />}
            </button>
          </div>
        </header>

        <main className="mx-auto w-full max-w-6xl flex-1 px-4 py-6 pb-24 md:px-8 md:pb-8">
          {children}
        </main>
      </div>

      {/* Mobile bottom nav */}
      <nav className="fixed inset-x-0 bottom-0 z-30 flex items-center justify-around border-t border-slate-200 bg-white/95 px-2 py-2 backdrop-blur-md dark:border-slate-800 dark:bg-slate-900/95 md:hidden">
        {NAV_ITEMS.map(({ id, label, icon: Icon }) => {
          const active = activeTab === id;
          return (
            <button
              key={id}
              type="button"
              onClick={() => onSelectTab(id)}
              className={`relative flex flex-col items-center gap-0.5 rounded-xl px-3 py-1.5 text-[11px] font-medium transition ${
                active
                  ? 'text-teal-700 dark:text-teal-300'
                  : 'text-slate-500 dark:text-slate-400'
              }`}
            >
              <Icon className="h-5 w-5" />
              <span>{label}</span>
              {id === 'admin' && pendingCount > 0 && (
                <span className="absolute top-0.5 right-1.5 h-2 w-2 rounded-full bg-amber-500" />
              )}
            </button>
          );
        })}
      </nav>
    </div>
  );
}
