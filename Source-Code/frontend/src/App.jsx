import { useCallback, useEffect, useState } from 'react';
import { api } from './api/client.js';
import { Layout } from './components/Layout.jsx';
import { DashboardPage } from './pages/DashboardPage.jsx';
import { DirectoryPage } from './pages/DirectoryPage.jsx';
import { DiscoverPage } from './pages/DiscoverPage.jsx';
import { NeedsPage } from './pages/NeedsPage.jsx';
import { AdminPage } from './pages/AdminPage.jsx';
import { SkillModal } from './components/SkillModal.jsx';
import { SkillDetailModal } from './components/SkillDetailModal.jsx';
import { NeedModal } from './components/NeedModal.jsx';
import { ResidentModal } from './components/ResidentModal.jsx';
import { SummaryReportModal } from './components/SummaryReportModal.jsx';
import { ConfirmDialog } from './components/ConfirmDialog.jsx';
import { Toast } from './components/Toast.jsx';

export default function App() {
  const [activeTab, setActiveTab] = useState('summary');
  const [darkMode, setDarkMode] = useState(() => {
    try {
      return localStorage.getItem('skillora-theme') === 'dark';
    } catch {
      return false;
    }
  });

  const [dbState, setDbState] = useState(null);
  const [skills, setSkills] = useState([]);
  const [residents, setResidents] = useState([]);
  const [needs, setNeeds] = useState([]);
  const [summary, setSummary] = useState(null);
  const [loading, setLoading] = useState(true);
  const [apiError, setApiError] = useState('');

  // Modals
  const [skillModal, setSkillModal] = useState({ open: false, item: null });
  const [detailSkill, setDetailSkill] = useState(null);
  const [needModal, setNeedModal] = useState({ open: false, item: null });
  const [activeResident, setActiveResident] = useState(null);
  const [reportModal, setReportModal] = useState({ open: false, text: '' });
  const [confirmState, setConfirmState] = useState({ open: false });
  const [saving, setSaving] = useState(false);
  const [toast, setToast] = useState(null);

  const showToast = useCallback((message, type = 'success') => {
    setToast({ message, type });
    setTimeout(() => setToast(null), 3200);
  }, []);

  useEffect(() => {
    document.documentElement.classList.toggle('dark', darkMode);
    try {
      localStorage.setItem('skillora-theme', darkMode ? 'dark' : 'light');
    } catch {
      // ignore storage errors
    }
  }, [darkMode]);

  const loadAll = useCallback(async () => {
    try {
      setApiError('');
      const [healthRes, skillsRes, residentsRes, needsRes, summaryRes] = await Promise.all([
        api.getHealth(),
        api.getSkills(),
        api.getResidents(),
        api.getNeeds(),
        api.getSummary(),
      ]);
      setDbState(healthRes.database);
      setSkills(skillsRes.data || []);
      setResidents(residentsRes.data || []);
      setNeeds(needsRes.data || []);
      setSummary(summaryRes.data || null);
    } catch (err) {
      setApiError(
        `Unable to reach the Skillora API (${err.message}). Make sure the Express backend is running on http://localhost:5000.`
      );
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadAll();
  }, [loadAll]);

  const handleSaveSkill = async (payload) => {
    setSaving(true);
    try {
      if (skillModal.item) {
        await api.updateSkill(skillModal.item.id, payload);
        showToast('Skill record updated.');
      } else {
        await api.createSkill(payload);
        showToast('New skill record added to the directory.');
      }
      setSkillModal({ open: false, item: null });
      await loadAll();
    } finally {
      setSaving(false);
    }
  };

  const handleDeleteSkill = (skill) => {
    setConfirmState({
      open: true,
      title: 'Delete skill record?',
      message: `Remove "${skill.title}" offered by ${skill.residentName} from the directory?`,
      confirmLabel: 'Delete',
      danger: true,
      onConfirm: async () => {
        setConfirmState({ open: false });
        try {
          await api.deleteSkill(skill.id);
          setDetailSkill(null);
          showToast('Skill record deleted.');
          await loadAll();
        } catch (err) {
          showToast(err.message, 'error');
        }
      },
    });
  };

  const handleUpdateSkillStatus = async (skill, patch) => {
    try {
      await api.updateSkillStatus(skill.id, patch);
      showToast('Record updated.');
      await loadAll();
    } catch (err) {
      showToast(err.message, 'error');
    }
  };

  const handleSaveNeed = async (payload) => {
    setSaving(true);
    try {
      if (needModal.item) {
        await api.updateNeed(needModal.item.id, payload);
        showToast('Community need updated.');
      } else {
        await api.createNeed(payload);
        showToast('Community need posted.');
      }
      setNeedModal({ open: false, item: null });
      await loadAll();
    } finally {
      setSaving(false);
    }
  };

  const handleQuickNeedStatus = async (need, status) => {
    try {
      await api.updateNeedStatus(need.id, { status });
      showToast(`Request marked as ${status}.`);
      await loadAll();
    } catch (err) {
      showToast(err.message, 'error');
    }
  };

  const handleDeleteNeed = (need) => {
    setConfirmState({
      open: true,
      title: 'Delete community need?',
      message: `Remove "${need.title}" from the community needs list?`,
      confirmLabel: 'Delete',
      danger: true,
      onConfirm: async () => {
        setConfirmState({ open: false });
        try {
          await api.deleteNeed(need.id);
          showToast('Community need removed.');
          await loadAll();
        } catch (err) {
          showToast(err.message, 'error');
        }
      },
    });
  };

  const handleExportReport = async () => {
    try {
      const res = await api.exportSummary();
      setReportModal({ open: true, text: res.data.text });
    } catch (err) {
      showToast(err.message, 'error');
    }
  };

  const handleResetDemo = () => {
    setConfirmState({
      open: true,
      title: 'Reset demo directory?',
      message: 'Restore the initial sample residents, skills, and community needs?',
      confirmLabel: 'Reset Data',
      danger: false,
      onConfirm: async () => {
        setConfirmState({ open: false });
        try {
          await api.resetDemo();
          showToast('Demo data restored.');
          await loadAll();
        } catch (err) {
          showToast(err.message, 'error');
        }
      },
    });
  };

  const pendingCount = summary?.totals?.pendingCount || 0;

  return (
    <Layout
      activeTab={activeTab}
      onSelectTab={setActiveTab}
      darkMode={darkMode}
      onToggleDark={() => setDarkMode((d) => !d)}
      dbState={dbState}
      pendingCount={pendingCount}
      onAddSkill={() => setSkillModal({ open: true, item: null })}
    >
      {apiError && (
        <div className="mb-5 flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-rose-200 bg-rose-50 px-5 py-4 text-sm text-rose-800 dark:border-rose-900 dark:bg-rose-950/50 dark:text-rose-200">
          <span>{apiError}</span>
          <button
            type="button"
            onClick={loadAll}
            className="rounded-xl bg-rose-700 px-3.5 py-1.5 text-xs font-medium text-white hover:bg-rose-800"
          >
            Retry
          </button>
        </div>
      )}

      {loading ? (
        <div className="rounded-2xl border border-slate-200 bg-white p-12 text-center text-sm text-slate-500 dark:border-slate-800 dark:bg-slate-900">
          Loading Skillora directory...
        </div>
      ) : (
        <>
          {activeTab === 'summary' && (
            <DashboardPage
              summary={summary}
              onExportReport={handleExportReport}
              onNavigate={setActiveTab}
              onViewSkill={setDetailSkill}
            />
          )}
          {activeTab === 'directory' && (
            <DirectoryPage
              skills={skills}
              onAdd={() => setSkillModal({ open: true, item: null })}
              onView={setDetailSkill}
              onEdit={(skill) => setSkillModal({ open: true, item: skill })}
              onDelete={handleDeleteSkill}
            />
          )}
          {activeTab === 'discover' && (
            <DiscoverPage residents={residents} onSelectResident={setActiveResident} />
          )}
          {activeTab === 'needs' && (
            <NeedsPage
              needs={needs}
              onAddNeed={() => setNeedModal({ open: true, item: null })}
              onEditNeed={(need) => setNeedModal({ open: true, item: need })}
              onDeleteNeed={handleDeleteNeed}
              onQuickStatus={handleQuickNeedStatus}
            />
          )}
          {activeTab === 'admin' && (
            <AdminPage
              skills={skills}
              dbState={dbState}
              onUpdateStatus={handleUpdateSkillStatus}
              onEdit={(skill) => setSkillModal({ open: true, item: skill })}
              onDelete={handleDeleteSkill}
              onResetDemo={handleResetDemo}
            />
          )}
        </>
      )}

      <SkillModal
        open={skillModal.open}
        initialSkill={skillModal.item}
        saving={saving}
        onSave={handleSaveSkill}
        onClose={() => setSkillModal({ open: false, item: null })}
      />

      <SkillDetailModal
        skill={detailSkill}
        onClose={() => setDetailSkill(null)}
        onEdit={(skill) => {
          setDetailSkill(null);
          setSkillModal({ open: true, item: skill });
        }}
        onDelete={handleDeleteSkill}
      />

      <NeedModal
        open={needModal.open}
        initialNeed={needModal.item}
        skills={skills}
        saving={saving}
        onSave={handleSaveNeed}
        onClose={() => setNeedModal({ open: false, item: null })}
      />

      <ResidentModal
        resident={activeResident}
        onClose={() => setActiveResident(null)}
        onSelectSkill={setDetailSkill}
      />

      <SummaryReportModal
        open={reportModal.open}
        reportText={reportModal.text}
        onClose={() => setReportModal({ open: false, text: '' })}
      />

      <ConfirmDialog
        open={confirmState.open}
        title={confirmState.title}
        message={confirmState.message}
        confirmLabel={confirmState.confirmLabel}
        danger={confirmState.danger}
        onConfirm={confirmState.onConfirm}
        onCancel={() => setConfirmState({ open: false })}
      />

      <Toast toast={toast} onDismiss={() => setToast(null)} />
    </Layout>
  );
}
