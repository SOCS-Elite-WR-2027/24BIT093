import { getPool, isMysqlActive } from '../db/pool.js';
import { fallbackStore, resetFallbackStore } from '../db/fallbackStore.js';

function parseTags(raw) {
  if (Array.isArray(raw)) {
    return raw.map((t) => String(t).trim()).filter(Boolean);
  }
  if (!raw) return [];
  return String(raw)
    .split(',')
    .map((t) => t.trim())
    .filter(Boolean);
}

function serializeTags(tags) {
  return parseTags(tags).join(',');
}

function mapSkillRow(row) {
  return {
    id: row.id,
    residentId: row.resident_id,
    residentName: row.resident_name,
    zone: row.zone,
    unitOrStreet: row.unit_or_street || '',
    contactInfo: row.contact_info,
    title: row.title,
    category: row.category,
    proficiency: row.proficiency,
    description: row.description,
    availability: row.availability,
    tags: parseTags(row.tags),
    status: row.status,
    isAvailable: Boolean(row.is_available),
    adminNote: row.admin_note || '',
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

function mapNeedRow(row) {
  return {
    id: row.id,
    title: row.title,
    category: row.category,
    requestedBy: row.requested_by,
    zone: row.zone,
    description: row.description,
    urgency: row.urgency,
    status: row.status,
    matchedSkillId: row.matched_skill_id,
    matchedSkillTitle: row.matched_skill_title || null,
    matchedResidentName: row.matched_resident_name || null,
    followUpNote: row.follow_up_note || '',
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

function enrichFallbackSkill(skill) {
  const resident = fallbackStore.residents.find((r) => r.id === skill.residentId);
  return {
    ...skill,
    residentName: resident?.name || 'Unknown Resident',
    zone: resident?.zone || 'Unassigned',
    unitOrStreet: resident?.unitOrStreet || '',
    contactInfo: resident?.contactInfo || '',
    tags: parseTags(skill.tags),
  };
}

function enrichFallbackNeed(need) {
  const skill = need.matchedSkillId
    ? fallbackStore.skills.find((s) => s.id === need.matchedSkillId)
    : null;
  const resident = skill
    ? fallbackStore.residents.find((r) => r.id === skill.residentId)
    : null;
  return {
    ...need,
    matchedSkillTitle: skill?.title || null,
    matchedResidentName: resident?.name || null,
  };
}

function filterAndSortSkills(skills, filters = {}) {
  const q = (filters.search || '').trim().toLowerCase();
  const category = (filters.category || '').trim();
  const status = (filters.status || '').trim().toLowerCase();
  const zone = (filters.zone || '').trim();
  const availableOnly =
    filters.available === 'true' || filters.available === true || filters.available === '1';

  let list = skills.filter((item) => {
    if (category && category !== 'All' && item.category !== category) return false;
    if (status && status !== 'all' && item.status !== status) return false;
    if (zone && zone !== 'All' && item.zone !== zone) return false;
    if (availableOnly && !item.isAvailable) return false;
    if (q) {
      const haystack = [
        item.title,
        item.category,
        item.residentName,
        item.zone,
        item.description,
        item.availability,
        ...(item.tags || []),
      ]
        .join(' ')
        .toLowerCase();
      if (!haystack.includes(q)) return false;
    }
    return true;
  });

  switch (filters.sort) {
    case 'title':
      list.sort((a, b) => a.title.localeCompare(b.title));
      break;
    case 'resident':
      list.sort((a, b) => a.residentName.localeCompare(b.residentName));
      break;
    case 'oldest':
      list.sort((a, b) => new Date(a.createdAt) - new Date(b.createdAt));
      break;
    case 'newest':
    default:
      list.sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
      break;
  }

  return list;
}

export async function listSkills(filters = {}) {
  if (isMysqlActive()) {
    const pool = getPool();
    const [rows] = await pool.query(`
      SELECT s.*, r.name AS resident_name, r.zone, r.unit_or_street, r.contact_info
      FROM skills s
      JOIN residents r ON r.id = s.resident_id
      ORDER BY s.created_at DESC
    `);
    return filterAndSortSkills(rows.map(mapSkillRow), filters);
  }
  return filterAndSortSkills(fallbackStore.skills.map(enrichFallbackSkill), filters);
}

export async function getSkillById(id) {
  const numId = Number(id);
  if (isMysqlActive()) {
    const pool = getPool();
    const [rows] = await pool.query(
      `
      SELECT s.*, r.name AS resident_name, r.zone, r.unit_or_street, r.contact_info
      FROM skills s
      JOIN residents r ON r.id = s.resident_id
      WHERE s.id = ?
      `,
      [numId]
    );
    return rows.length ? mapSkillRow(rows[0]) : null;
  }
  const found = fallbackStore.skills.find((s) => s.id === numId);
  return found ? enrichFallbackSkill(found) : null;
}

async function upsertResidentMysql(conn, payload) {
  const [existing] = await conn.query(
    'SELECT id FROM residents WHERE name = ? AND zone = ? LIMIT 1',
    [payload.residentName, payload.zone]
  );
  if (existing.length) {
    const id = existing[0].id;
    await conn.query(
      'UPDATE residents SET contact_info = ?, unit_or_street = COALESCE(NULLIF(?, ""), unit_or_street) WHERE id = ?',
      [payload.contactInfo, payload.unitOrStreet || '', id]
    );
    return id;
  }
  const [insertRes] = await conn.query(
    'INSERT INTO residents (name, zone, unit_or_street, contact_info, bio) VALUES (?, ?, ?, ?, ?)',
    [payload.residentName, payload.zone, payload.unitOrStreet || '', payload.contactInfo, '']
  );
  return insertRes.insertId;
}

export async function createSkill(payload) {
  const tags = parseTags(payload.tags);
  if (isMysqlActive()) {
    const pool = getPool();
    const conn = await pool.getConnection();
    try {
      await conn.beginTransaction();
      const residentId = await upsertResidentMysql(conn, payload);
      const [result] = await conn.query(
        `
        INSERT INTO skills
          (resident_id, title, category, proficiency, description, availability, tags, status, is_available, admin_note)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        `,
        [
          residentId,
          payload.title,
          payload.category,
          payload.proficiency,
          payload.description,
          payload.availability,
          serializeTags(tags),
          payload.status || 'pending',
          payload.isAvailable === false ? 0 : 1,
          payload.adminNote || '',
        ]
      );
      await conn.commit();
      return await getSkillById(result.insertId);
    } catch (err) {
      await conn.rollback();
      throw err;
    } finally {
      conn.release();
    }
  }

  let resident = fallbackStore.residents.find(
    (r) =>
      r.name.toLowerCase() === payload.residentName.toLowerCase() &&
      r.zone.toLowerCase() === payload.zone.toLowerCase()
  );
  const timestamp = new Date().toISOString();
  if (!resident) {
    resident = {
      id: fallbackStore.nextResidentId++,
      name: payload.residentName,
      zone: payload.zone,
      unitOrStreet: payload.unitOrStreet || '',
      contactInfo: payload.contactInfo,
      bio: '',
      createdAt: timestamp,
      updatedAt: timestamp,
    };
    fallbackStore.residents.push(resident);
  } else {
    resident.contactInfo = payload.contactInfo;
    if (payload.unitOrStreet) resident.unitOrStreet = payload.unitOrStreet;
    resident.updatedAt = timestamp;
  }

  const record = {
    id: fallbackStore.nextSkillId++,
    residentId: resident.id,
    title: payload.title,
    category: payload.category,
    proficiency: payload.proficiency,
    description: payload.description,
    availability: payload.availability,
    tags,
    status: payload.status || 'pending',
    isAvailable: payload.isAvailable === false ? false : true,
    adminNote: payload.adminNote || '',
    createdAt: timestamp,
    updatedAt: timestamp,
  };
  fallbackStore.skills.unshift(record);
  return enrichFallbackSkill(record);
}

export async function updateSkill(id, payload) {
  const numId = Number(id);
  const tags = parseTags(payload.tags);
  if (isMysqlActive()) {
    const pool = getPool();
    const conn = await pool.getConnection();
    try {
      await conn.beginTransaction();
      const [existingRows] = await conn.query('SELECT id FROM skills WHERE id = ?', [numId]);
      if (!existingRows.length) {
        await conn.rollback();
        return null;
      }
      const residentId = await upsertResidentMysql(conn, payload);
      await conn.query(
        `
        UPDATE skills
        SET resident_id = ?, title = ?, category = ?, proficiency = ?,
            description = ?, availability = ?, tags = ?, status = ?,
            is_available = ?, admin_note = ?
        WHERE id = ?
        `,
        [
          residentId,
          payload.title,
          payload.category,
          payload.proficiency,
          payload.description,
          payload.availability,
          serializeTags(tags),
          payload.status || 'pending',
          payload.isAvailable === false ? 0 : 1,
          payload.adminNote || '',
          numId,
        ]
      );
      await conn.commit();
      return await getSkillById(numId);
    } catch (err) {
      await conn.rollback();
      throw err;
    } finally {
      conn.release();
    }
  }

  const idx = fallbackStore.skills.findIndex((s) => s.id === numId);
  if (idx === -1) return null;

  const timestamp = new Date().toISOString();
  let resident = fallbackStore.residents.find(
    (r) =>
      r.name.toLowerCase() === payload.residentName.toLowerCase() &&
      r.zone.toLowerCase() === payload.zone.toLowerCase()
  );
  if (!resident) {
    resident = {
      id: fallbackStore.nextResidentId++,
      name: payload.residentName,
      zone: payload.zone,
      unitOrStreet: payload.unitOrStreet || '',
      contactInfo: payload.contactInfo,
      bio: '',
      createdAt: timestamp,
      updatedAt: timestamp,
    };
    fallbackStore.residents.push(resident);
  } else {
    resident.contactInfo = payload.contactInfo;
    if (payload.unitOrStreet !== undefined) resident.unitOrStreet = payload.unitOrStreet;
    resident.updatedAt = timestamp;
  }

  const updated = {
    ...fallbackStore.skills[idx],
    residentId: resident.id,
    title: payload.title,
    category: payload.category,
    proficiency: payload.proficiency,
    description: payload.description,
    availability: payload.availability,
    tags,
    status: payload.status ?? fallbackStore.skills[idx].status,
    isAvailable: payload.isAvailable === false ? false : true,
    adminNote: payload.adminNote ?? fallbackStore.skills[idx].adminNote,
    updatedAt: timestamp,
  };
  fallbackStore.skills[idx] = updated;
  return enrichFallbackSkill(updated);
}

export async function updateSkillStatus(id, { status, adminNote, isAvailable }) {
  const numId = Number(id);
  if (isMysqlActive()) {
    const pool = getPool();
    const fields = [];
    const values = [];
    if (status !== undefined) {
      fields.push('status = ?');
      values.push(status);
    }
    if (adminNote !== undefined) {
      fields.push('admin_note = ?');
      values.push(adminNote);
    }
    if (isAvailable !== undefined) {
      fields.push('is_available = ?');
      values.push(isAvailable ? 1 : 0);
    }
    if (!fields.length) return await getSkillById(numId);
    values.push(numId);
    const [res] = await pool.query(`UPDATE skills SET ${fields.join(', ')} WHERE id = ?`, values);
    if (!res.affectedRows) return null;
    return await getSkillById(numId);
  }

  const item = fallbackStore.skills.find((s) => s.id === numId);
  if (!item) return null;
  if (status !== undefined) item.status = status;
  if (adminNote !== undefined) item.adminNote = adminNote;
  if (isAvailable !== undefined) item.isAvailable = Boolean(isAvailable);
  item.updatedAt = new Date().toISOString();
  return enrichFallbackSkill(item);
}

export async function deleteSkill(id) {
  const numId = Number(id);
  if (isMysqlActive()) {
    const pool = getPool();
    const [res] = await pool.query('DELETE FROM skills WHERE id = ?', [numId]);
    return res.affectedRows > 0;
  }
  const idx = fallbackStore.skills.findIndex((s) => s.id === numId);
  if (idx === -1) return false;
  fallbackStore.skills.splice(idx, 1);
  for (const need of fallbackStore.needs) {
    if (need.matchedSkillId === numId) need.matchedSkillId = null;
  }
  return true;
}

export async function listResidents(filters = {}) {
  const skills = await listSkills();
  let residents;

  if (isMysqlActive()) {
    const pool = getPool();
    const [rows] = await pool.query('SELECT * FROM residents ORDER BY name ASC');
    residents = rows.map((r) => ({
      id: r.id,
      name: r.name,
      zone: r.zone,
      unitOrStreet: r.unit_or_street || '',
      contactInfo: r.contact_info,
      bio: r.bio || '',
      createdAt: r.created_at,
    }));
  } else {
    residents = fallbackStore.residents.map((r) => ({ ...r }));
  }

  const q = (filters.search || '').trim().toLowerCase();
  const zone = (filters.zone || '').trim();
  const category = (filters.category || '').trim();

  return residents
    .map((resident) => {
      const offered = skills.filter((s) => s.residentId === resident.id && s.status !== 'archived');
      return {
        ...resident,
        skills: offered,
        skillCount: offered.length,
        availableSkillCount: offered.filter((s) => s.isAvailable).length,
        categories: [...new Set(offered.map((s) => s.category))],
      };
    })
    .filter((r) => {
      if (r.skillCount === 0) return false;
      if (zone && zone !== 'All' && r.zone !== zone) return false;
      if (category && category !== 'All' && !r.categories.includes(category)) return false;
      if (q) {
        const hay = [
          r.name,
          r.zone,
          r.bio,
          ...r.skills.map((s) => `${s.title} ${s.category} ${(s.tags || []).join(' ')}`),
        ]
          .join(' ')
          .toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    })
    .sort((a, b) => a.name.localeCompare(b.name));
}

export async function listNeeds(filters = {}) {
  let needs;
  if (isMysqlActive()) {
    const pool = getPool();
    const [rows] = await pool.query(`
      SELECT n.*, s.title AS matched_skill_title, r.name AS matched_resident_name
      FROM community_needs n
      LEFT JOIN skills s ON s.id = n.matched_skill_id
      LEFT JOIN residents r ON r.id = s.resident_id
      ORDER BY n.created_at DESC
    `);
    needs = rows.map(mapNeedRow);
  } else {
    needs = fallbackStore.needs
      .map(enrichFallbackNeed)
      .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
  }

  const status = (filters.status || '').trim().toLowerCase();
  const q = (filters.search || '').trim().toLowerCase();
  return needs.filter((n) => {
    if (status && status !== 'all' && n.status !== status) return false;
    if (q) {
      const hay = [n.title, n.category, n.requestedBy, n.zone, n.description, n.followUpNote]
        .join(' ')
        .toLowerCase();
      if (!hay.includes(q)) return false;
    }
    return true;
  });
}

export async function createNeed(payload) {
  if (isMysqlActive()) {
    const pool = getPool();
    const matchedId = payload.matchedSkillId ? Number(payload.matchedSkillId) : null;
    const status = matchedId && !payload.status ? 'matched' : payload.status || 'open';
    const [res] = await pool.query(
      `
      INSERT INTO community_needs
        (title, category, requested_by, zone, description, urgency, status, matched_skill_id, follow_up_note)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      `,
      [
        payload.title,
        payload.category,
        payload.requestedBy,
        payload.zone,
        payload.description,
        payload.urgency || 'Medium',
        status,
        matchedId,
        payload.followUpNote || '',
      ]
    );
    const all = await listNeeds();
    return all.find((n) => n.id === res.insertId);
  }

  const timestamp = new Date().toISOString();
  const matchedSkillId = payload.matchedSkillId ? Number(payload.matchedSkillId) : null;
  const need = {
    id: fallbackStore.nextNeedId++,
    title: payload.title,
    category: payload.category,
    requestedBy: payload.requestedBy,
    zone: payload.zone,
    description: payload.description,
    urgency: payload.urgency || 'Medium',
    status: matchedSkillId && !payload.status ? 'matched' : payload.status || 'open',
    matchedSkillId,
    followUpNote: payload.followUpNote || '',
    createdAt: timestamp,
    updatedAt: timestamp,
  };
  fallbackStore.needs.unshift(need);
  return enrichFallbackNeed(need);
}

export async function updateNeed(id, payload) {
  const numId = Number(id);
  if (isMysqlActive()) {
    const pool = getPool();
    const [existing] = await pool.query('SELECT * FROM community_needs WHERE id = ?', [numId]);
    if (!existing.length) return null;
    const cur = existing[0];
    const matchedId =
      payload.matchedSkillId === undefined
        ? cur.matched_skill_id
        : payload.matchedSkillId
          ? Number(payload.matchedSkillId)
          : null;
    await pool.query(
      `
      UPDATE community_needs
      SET title = ?, category = ?, requested_by = ?, zone = ?, description = ?,
          urgency = ?, status = ?, matched_skill_id = ?, follow_up_note = ?
      WHERE id = ?
      `,
      [
        payload.title ?? cur.title,
        payload.category ?? cur.category,
        payload.requestedBy ?? cur.requested_by,
        payload.zone ?? cur.zone,
        payload.description ?? cur.description,
        payload.urgency ?? cur.urgency,
        payload.status ?? cur.status,
        matchedId,
        payload.followUpNote ?? cur.follow_up_note,
        numId,
      ]
    );
    const all = await listNeeds();
    return all.find((n) => n.id === numId) || null;
  }

  const need = fallbackStore.needs.find((n) => n.id === numId);
  if (!need) return null;
  if (payload.title !== undefined) need.title = payload.title;
  if (payload.category !== undefined) need.category = payload.category;
  if (payload.requestedBy !== undefined) need.requestedBy = payload.requestedBy;
  if (payload.zone !== undefined) need.zone = payload.zone;
  if (payload.description !== undefined) need.description = payload.description;
  if (payload.urgency !== undefined) need.urgency = payload.urgency;
  if (payload.status !== undefined) need.status = payload.status;
  if (payload.matchedSkillId !== undefined) {
    need.matchedSkillId = payload.matchedSkillId ? Number(payload.matchedSkillId) : null;
  }
  if (payload.followUpNote !== undefined) need.followUpNote = payload.followUpNote;
  need.updatedAt = new Date().toISOString();
  return enrichFallbackNeed(need);
}

export async function deleteNeed(id) {
  const numId = Number(id);
  if (isMysqlActive()) {
    const pool = getPool();
    const [res] = await pool.query('DELETE FROM community_needs WHERE id = ?', [numId]);
    return res.affectedRows > 0;
  }
  const idx = fallbackStore.needs.findIndex((n) => n.id === numId);
  if (idx === -1) return false;
  fallbackStore.needs.splice(idx, 1);
  return true;
}

export async function getDirectorySummary() {
  const [skills, needs] = await Promise.all([listSkills(), listNeeds()]);
  const activeSkills = skills.filter((s) => s.status !== 'archived');
  const uniqueResidents = new Set(activeSkills.map((s) => s.residentId)).size;

  const byCategoryMap = new Map();
  const byZoneMap = new Map();

  for (const skill of activeSkills) {
    byCategoryMap.set(skill.category, (byCategoryMap.get(skill.category) || 0) + 1);
    byZoneMap.set(skill.zone, (byZoneMap.get(skill.zone) || 0) + 1);
  }

  const byCategory = [...byCategoryMap.entries()]
    .map(([category, count]) => ({ category, count }))
    .sort((a, b) => b.count - a.count);

  const byZone = [...byZoneMap.entries()]
    .map(([zone, count]) => ({ zone, count }))
    .sort((a, b) => b.count - a.count);

  return {
    generatedAt: new Date().toISOString(),
    totals: {
      totalSkills: activeSkills.length,
      allRecords: skills.length,
      uniqueResidents,
      availableNow: activeSkills.filter((s) => s.isAvailable).length,
      verifiedCount: skills.filter((s) => s.status === 'verified').length,
      pendingCount: skills.filter((s) => s.status === 'pending').length,
      flaggedCount: skills.filter((s) => s.status === 'flagged').length,
      archivedCount: skills.filter((s) => s.status === 'archived').length,
      openNeeds: needs.filter((n) => n.status === 'open').length,
      matchedNeeds: needs.filter((n) => n.status === 'matched').length,
      resolvedNeeds: needs.filter((n) => n.status === 'resolved').length,
      totalNeeds: needs.length,
    },
    byCategory,
    byZone,
    recentSkills: skills.slice(0, 5),
    openNeedsPreview: needs.filter((n) => n.status !== 'resolved').slice(0, 4),
  };
}

export async function resetDemoData() {
  if (isMysqlActive()) {
    throw new Error('Demo reset is disabled when connected to a live MySQL database.');
  }
  resetFallbackStore();
  return getDirectorySummary();
}
