const db = require('../config/db');
const AppError = require('../utils/appError');
const { ROLE } = require('../utils/constants');

const allowedStatuses = ['lead', 'contact_established', 'negotiation', 'contract', 'customer', 'lost'];
const allowedSources = ['website', 'recommendation', 'cold_call', 'social_networks', 'other'];

function assertClientPayload(payload, partial = false) {
  const hasName = payload.fullName || payload.full_name;
  const phone = payload.phone ?? null;
  const email = payload.email ?? null;

  if (!partial && !hasName) throw new AppError('fullName is required', 400);
  if (!partial && !phone && !email) throw new AppError('phone or email is required', 400);

  if (payload.status && !allowedStatuses.includes(payload.status)) {
    throw new AppError('Invalid client status', 400);
  }
  if (payload.source && !allowedSources.includes(payload.source)) {
    throw new AppError('Invalid client source', 400);
  }
}

function resolveManagerFilter(reqUser, managerIdFromQuery) {
  if (reqUser.role === ROLE.ADMIN) {
    return managerIdFromQuery || null;
  }
  return reqUser.id;
}

async function listClients({ reqUser, search, status, managerId, source, includeArchived = false }) {
  const params = [];
  const where = [];

  if (!includeArchived) where.push('c.is_archived = FALSE');

  const effectiveManagerId = resolveManagerFilter(reqUser, managerId);
  if (effectiveManagerId) {
    params.push(effectiveManagerId);
    where.push(`c.responsible_manager_id = $${params.length}`);
  }

  if (status) {
    params.push(status);
    where.push(`c.status = $${params.length}`);
  }

  if (source) {
    params.push(source);
    where.push(`c.source = $${params.length}`);
  }

  if (search) {
    params.push(`%${search.toLowerCase()}%`);
    where.push(`(
      LOWER(c.full_name) LIKE $${params.length}
      OR LOWER(COALESCE(c.phone, '')) LIKE $${params.length}
      OR LOWER(COALESCE(c.email, '')) LIKE $${params.length}
    )`);
  }

  const sql = `
    SELECT c.*, u.full_name AS responsible_manager_name
    FROM clients c
    JOIN users u ON u.id = c.responsible_manager_id
    ${where.length ? 'WHERE ' + where.join(' AND ') : ''}
    ORDER BY c.updated_at DESC
  `;

  const result = await db.query(sql, params);
  return result.rows;
}

async function getClientById(id, reqUser) {
  const params = [id];
  let access = '';
  if (reqUser.role !== ROLE.ADMIN) {
    params.push(reqUser.id);
    access = `AND c.responsible_manager_id = $${params.length}`;
  }

  const result = await db.query(
    `SELECT c.*, u.full_name AS responsible_manager_name
     FROM clients c
     JOIN users u ON u.id = c.responsible_manager_id
     WHERE c.id = $1 AND c.is_archived = FALSE ${access}`,
    params
  );

  if (result.rowCount === 0) throw new AppError('Client not found', 404);
  return result.rows[0];
}

async function createClient(payload, reqUser) {
  assertClientPayload(payload);

  const managerId = reqUser.role === ROLE.ADMIN && payload.responsibleManagerId
    ? payload.responsibleManagerId
    : reqUser.id;

  const status = payload.status || 'lead';
  const source = payload.source || 'other';

  const client = await db.pool.connect();
  try {
    await client.query('BEGIN');

    const result = await client.query(
      `INSERT INTO clients (
        full_name, phone, email, source, status, responsible_manager_id, comments,
        created_at, updated_at, last_status_change_at
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, COALESCE($8::timestamptz, NOW()), NOW(), NOW())
      RETURNING *`,
      [
        payload.fullName,
        payload.phone || null,
        payload.email || null,
        source,
        status,
        managerId,
        payload.comments || null,
        payload.createdAt || null,
      ]
    );

    const created = result.rows[0];
    await client.query(
      `INSERT INTO status_history (client_id, old_status, new_status, changed_by)
       VALUES ($1, NULL, $2, $3)`,
      [created.id, status, reqUser.id]
    );

    await client.query('COMMIT');
    return created;
  } catch (err) {
    await client.query('ROLLBACK');
    throw err;
  } finally {
    client.release();
  }
}

async function updateClient(id, payload, reqUser) {
  assertClientPayload(payload, true);
  const current = await getClientById(id, reqUser);

  const nextStatus = payload.status || current.status;
  const managerId = reqUser.role === ROLE.ADMIN && payload.responsibleManagerId
    ? payload.responsibleManagerId
    : current.responsible_manager_id;

  const statusChanged = nextStatus !== current.status;

  const client = await db.pool.connect();
  try {
    await client.query('BEGIN');

    const result = await client.query(
      `UPDATE clients
       SET full_name = COALESCE($1, full_name),
           phone = $2,
           email = $3,
           source = COALESCE($4, source),
           status = COALESCE($5, status),
           responsible_manager_id = COALESCE($6, responsible_manager_id),
           comments = $7,
           updated_at = NOW(),
           last_status_change_at = CASE WHEN $8::boolean THEN NOW() ELSE last_status_change_at END
       WHERE id = $9
       RETURNING *`,
      [
        payload.fullName ?? current.full_name,
        payload.phone ?? current.phone,
        payload.email ?? current.email,
        payload.source ?? current.source,
        nextStatus,
        managerId,
        payload.comments ?? current.comments,
        statusChanged,
        id,
      ]
    );

    if (statusChanged) {
      await client.query(
        `INSERT INTO status_history (client_id, old_status, new_status, changed_by)
         VALUES ($1, $2, $3, $4)`,
        [id, current.status, nextStatus, reqUser.id]
      );
    }

    await client.query('COMMIT');
    return result.rows[0];
  } catch (err) {
    await client.query('ROLLBACK');
    throw err;
  } finally {
    client.release();
  }
}

async function archiveClient(id, reqUser) {
  await getClientById(id, reqUser);
  const result = await db.query(
    `UPDATE clients SET is_archived = TRUE, updated_at = NOW() WHERE id = $1 RETURNING id`,
    [id]
  );
  return result.rows[0];
}

async function getStatusHistory(clientId, reqUser) {
  await getClientById(clientId, reqUser);
  const result = await db.query(
    `SELECT sh.*, u.full_name AS changed_by_name
     FROM status_history sh
     JOIN users u ON u.id = sh.changed_by
     WHERE sh.client_id = $1
     ORDER BY sh.changed_at DESC`,
    [clientId]
  );
  return result.rows;
}

module.exports = {
  listClients,
  getClientById,
  createClient,
  updateClient,
  archiveClient,
  getStatusHistory,
};
