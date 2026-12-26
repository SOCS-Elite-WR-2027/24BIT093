const API_BASE = import.meta.env.VITE_API_URL || '/api';

async function request(path, options = {}) {
  const res = await fetch(`${API_BASE}${path}`, {
    headers: {
      'Content-Type': 'application/json',
      ...(options.headers || {}),
    },
    ...options,
  });

  const payload = await res.json().catch(() => ({}));
  if (!res.ok) {
    const details = Array.isArray(payload.details) ? ` ${payload.details.join(' ')}` : '';
    throw new Error(`${payload.error || 'Request failed'}${details}`);
  }
  return payload;
}

function toQuery(params = {}) {
  const qs = new URLSearchParams();
  Object.entries(params).forEach(([key, value]) => {
    if (value !== undefined && value !== null && value !== '' && value !== 'All' && value !== 'all') {
      qs.set(key, String(value));
    }
  });
  const str = qs.toString();
  return str ? `?${str}` : '';
}

export const api = {
  getHealth: () => request('/health'),

  getSkills: (filters) => request(`/skills${toQuery(filters)}`),
  getSkill: (id) => request(`/skills/${id}`),
  createSkill: (data) => request('/skills', { method: 'POST', body: JSON.stringify(data) }),
  updateSkill: (id, data) => request(`/skills/${id}`, { method: 'PUT', body: JSON.stringify(data) }),
  updateSkillStatus: (id, patch) =>
    request(`/skills/${id}/status`, { method: 'PATCH', body: JSON.stringify(patch) }),
  deleteSkill: (id) => request(`/skills/${id}`, { method: 'DELETE' }),

  getResidents: (filters) => request(`/residents${toQuery(filters)}`),

  getNeeds: (filters) => request(`/needs${toQuery(filters)}`),
  createNeed: (data) => request('/needs', { method: 'POST', body: JSON.stringify(data) }),
  updateNeed: (id, data) => request(`/needs/${id}`, { method: 'PUT', body: JSON.stringify(data) }),
  updateNeedStatus: (id, patch) =>
    request(`/needs/${id}/status`, { method: 'PATCH', body: JSON.stringify(patch) }),
  deleteNeed: (id) => request(`/needs/${id}`, { method: 'DELETE' }),

  getSummary: () => request('/summary'),
  exportSummary: () => request('/summary/export'),
  resetDemo: () => request('/summary/reset-demo', { method: 'POST' }),
};
