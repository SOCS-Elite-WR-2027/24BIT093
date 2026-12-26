export const VALID_CATEGORIES = [
  'Home Repair',
  'Tutoring',
  'Health & Care',
  'Tech Support',
  'Gardening',
  'Cooking',
  'Crafts',
  'Transport',
  'Other',
];

export const VALID_PROFICIENCIES = ['Beginner', 'Intermediate', 'Experienced', 'Certified'];
export const VALID_SKILL_STATUSES = ['verified', 'pending', 'flagged', 'archived'];
export const VALID_NEED_STATUSES = ['open', 'matched', 'resolved'];
export const VALID_URGENCIES = ['Low', 'Medium', 'High'];

function createValidationError(details) {
  const err = new Error('Validation failed');
  err.statusCode = 400;
  err.details = details;
  return err;
}

export function validateSkillPayload(body = {}) {
  const errors = [];
  const title = String(body.title || '').trim();
  const residentName = String(body.residentName || '').trim();
  const zone = String(body.zone || '').trim();
  const contactInfo = String(body.contactInfo || '').trim();
  const description = String(body.description || '').trim();
  const availability = String(body.availability || '').trim();
  const category = String(body.category || 'Other').trim();
  const proficiency = String(body.proficiency || 'Intermediate').trim();

  if (title.length < 3) errors.push('Skill title must be at least 3 characters.');
  if (residentName.length < 2) errors.push('Resident name is required.');
  if (zone.length < 2) errors.push('Neighbourhood zone is required.');
  if (contactInfo.length < 4) errors.push('Contact details are required.');
  if (description.length < 8) errors.push('Please provide a brief skill description.');
  if (availability.length < 3) errors.push('Availability schedule is required.');
  if (!VALID_CATEGORIES.includes(category)) errors.push('Invalid category.');
  if (!VALID_PROFICIENCIES.includes(proficiency)) errors.push('Invalid proficiency level.');
  if (body.status && !VALID_SKILL_STATUSES.includes(body.status)) {
    errors.push('Invalid record status.');
  }

  if (errors.length) throw createValidationError(errors);

  return {
    title,
    residentName,
    zone,
    unitOrStreet: String(body.unitOrStreet || '').trim(),
    contactInfo,
    description,
    availability,
    category,
    proficiency,
    tags: body.tags || [],
    status: body.status || 'pending',
    isAvailable: body.isAvailable !== false,
    adminNote: String(body.adminNote || '').trim(),
  };
}

export function validateNeedPayload(body = {}) {
  const errors = [];
  const title = String(body.title || '').trim();
  const requestedBy = String(body.requestedBy || '').trim();
  const zone = String(body.zone || '').trim();
  const description = String(body.description || '').trim();
  const category = String(body.category || 'Other').trim();
  const urgency = String(body.urgency || 'Medium').trim();

  if (title.length < 4) errors.push('Request title must be at least 4 characters.');
  if (requestedBy.length < 2) errors.push('Requester name is required.');
  if (zone.length < 2) errors.push('Neighbourhood zone is required.');
  if (description.length < 8) errors.push('Please describe the community need.');
  if (!VALID_CATEGORIES.includes(category)) errors.push('Invalid category.');
  if (!VALID_URGENCIES.includes(urgency)) errors.push('Invalid urgency level.');
  if (body.status && !VALID_NEED_STATUSES.includes(body.status)) {
    errors.push('Invalid need status.');
  }

  if (errors.length) throw createValidationError(errors);

  return {
    title,
    requestedBy,
    zone,
    description,
    category,
    urgency,
    status: body.status || undefined,
    matchedSkillId: body.matchedSkillId || null,
    followUpNote: String(body.followUpNote || '').trim(),
  };
}
