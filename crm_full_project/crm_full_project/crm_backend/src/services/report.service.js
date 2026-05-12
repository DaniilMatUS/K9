const db = require('../config/db');
const { ROLE } = require('../utils/constants');
const AppError = require('../utils/appError');

const statusOrderSql = `CASE status
  WHEN 'lead' THEN 1
  WHEN 'contact_established' THEN 2
  WHEN 'negotiation' THEN 3
  WHEN 'contract' THEN 4
  WHEN 'customer' THEN 5
  WHEN 'lost' THEN 6
  ELSE 99 END`;

function normalizePeriod(from, to) {
  const periodFrom = from ? new Date(from) : new Date(new Date().getFullYear(), new Date().getMonth(), 1);
  const periodTo = to ? new Date(to) : new Date();

  if (Number.isNaN(periodFrom.getTime()) || Number.isNaN(periodTo.getTime())) {
    throw new AppError('Invalid date range', 400);
  }

  return {
    from: periodFrom.toISOString(),
    to: periodTo.toISOString(),
  };
}

function managerScope(reqUser, managerId, params) {
  if (reqUser.role === ROLE.ADMIN) {
    if (managerId) {
      params.push(managerId);
      return `AND c.responsible_manager_id = $${params.length}`;
    }
    return '';
  }
  params.push(reqUser.id);
  return `AND c.responsible_manager_id = $${params.length}`;
}

async function getDashboard(reqUser) {
  const now = new Date();
  const monthStart = new Date(now.getFullYear(), now.getMonth(), 1).toISOString();
  const todayStart = new Date(now.getFullYear(), now.getMonth(), now.getDate()).toISOString();
  const params = [monthStart, todayStart];
  const scope = managerScope(reqUser, null, params);

  const result = await db.query(
    `SELECT
       COUNT(*) FILTER (WHERE c.created_at >= $2) AS new_today,
       COUNT(*) FILTER (WHERE c.status IN ('contact_established','negotiation','contract')) AS active_deals,
       COUNT(*) FILTER (WHERE c.created_at >= $1) AS month_total,
       COUNT(*) FILTER (WHERE c.created_at >= $1 AND c.status = 'customer') AS month_customers
     FROM clients c
     WHERE c.is_archived = FALSE ${scope}`,
    params
  );

  const row = result.rows[0];
  const monthTotal = Number(row.month_total || 0);
  const monthCustomers = Number(row.month_customers || 0);

  return {
    newToday: Number(row.new_today || 0),
    activeDeals: Number(row.active_deals || 0),
    monthConversion: monthTotal === 0 ? 0 : Number(((monthCustomers / monthTotal) * 100).toFixed(2)),
  };
}

async function getFunnelConversion({ reqUser, from, to, managerId }) {
  const period = normalizePeriod(from, to);
  const params = [period.from, period.to];
  const scope = managerScope(reqUser, managerId, params);

  const result = await db.query(
    `SELECT status, COUNT(*)::int AS count
     FROM clients c
     WHERE c.is_archived = FALSE
       AND c.created_at BETWEEN $1 AND $2
       ${scope}
     GROUP BY status
     ORDER BY ${statusOrderSql}`,
    params
  );

  const total = result.rows.reduce((sum, row) => sum + Number(row.count), 0);
  const customers = result.rows
    .filter((row) => row.status === 'customer')
    .reduce((sum, row) => sum + Number(row.count), 0);

  return {
    period,
    stages: result.rows.map((row) => ({
      status: row.status,
      count: Number(row.count),
      share: total === 0 ? 0 : Number(((Number(row.count) / total) * 100).toFixed(2)),
    })),
    total,
    leadToCustomerConversion: total === 0 ? 0 : Number(((customers / total) * 100).toFixed(2)),
  };
}

async function getManagerProgress({ reqUser, from, to, managerId }) {
  const period = normalizePeriod(from, to);
  const params = [period.from, period.to];

  let managerWhere = '';
  if (reqUser.role === ROLE.MANAGER) {
    params.push(reqUser.id);
    managerWhere = `AND u.id = $${params.length}`;
  } else if (managerId) {
    params.push(managerId);
    managerWhere = `AND u.id = $${params.length}`;
  }

  const result = await db.query(
    `WITH stats AS (
       SELECT
         u.id AS manager_id,
         u.full_name AS manager_name,
         COUNT(c.id) FILTER (WHERE c.created_at BETWEEN $1 AND $2 AND c.is_archived = FALSE)::int AS new_clients,
         COUNT(c.id) FILTER (WHERE c.status = 'customer' AND c.last_status_change_at BETWEEN $1 AND $2 AND c.is_archived = FALSE)::int AS successful_deals,
         AVG(EXTRACT(EPOCH FROM (c.last_status_change_at - c.created_at)) / 86400)
           FILTER (WHERE c.status = 'customer' AND c.last_status_change_at BETWEEN $1 AND $2 AND c.is_archived = FALSE) AS avg_deal_days,
         COUNT(c.id) FILTER (WHERE c.created_at BETWEEN $1 AND $2 AND c.is_archived = FALSE)::numeric AS total_for_conversion,
         COUNT(c.id) FILTER (WHERE c.status = 'customer' AND c.created_at BETWEEN $1 AND $2 AND c.is_archived = FALSE)::numeric AS customers_for_conversion
       FROM users u
       LEFT JOIN clients c ON c.responsible_manager_id = u.id
       WHERE u.role = 'manager' ${managerWhere}
       GROUP BY u.id, u.full_name
     )
     SELECT
       *,
       CASE WHEN total_for_conversion = 0 THEN 0
            ELSE ROUND((customers_for_conversion / total_for_conversion) * 100, 2)
       END AS conversion,
       RANK() OVER (
         ORDER BY successful_deals DESC,
                  CASE WHEN total_for_conversion = 0 THEN 0 ELSE customers_for_conversion / total_for_conversion END DESC,
                  COALESCE(avg_deal_days, 999999) ASC
       )::int AS rating
     FROM stats
     ORDER BY rating ASC, manager_name ASC`,
    params
  );

  return {
    period,
    managers: result.rows.map((row) => ({
      managerId: row.manager_id,
      managerName: row.manager_name,
      newClients: Number(row.new_clients),
      successfulDeals: Number(row.successful_deals),
      avgDealDays: row.avg_deal_days === null ? null : Number(Number(row.avg_deal_days).toFixed(2)),
      conversion: Number(row.conversion),
      rating: Number(row.rating),
    })),
  };
}

async function getSourceEffectiveness({ reqUser, from, to, managerId }) {
  const period = normalizePeriod(from, to);
  const params = [period.from, period.to];
  const scope = managerScope(reqUser, managerId, params);

  const result = await db.query(
    `SELECT
       c.source,
       COUNT(*)::int AS total,
       COUNT(*) FILTER (WHERE c.status = 'customer')::int AS customers,
       CASE WHEN COUNT(*) = 0 THEN 0
            ELSE ROUND((COUNT(*) FILTER (WHERE c.status = 'customer')::numeric / COUNT(*)::numeric) * 100, 2)
       END AS conversion
     FROM clients c
     WHERE c.is_archived = FALSE
       AND c.created_at BETWEEN $1 AND $2
       ${scope}
     GROUP BY c.source
     ORDER BY conversion DESC, total DESC, c.source ASC`,
    params
  );

  return {
    period,
    sources: result.rows.map((row) => ({
      source: row.source,
      total: Number(row.total),
      customers: Number(row.customers),
      conversion: Number(row.conversion),
    })),
  };
}

async function getNewClientsDynamics({ reqUser, from, to, managerId, groupBy = 'day' }) {
  if (!['day', 'week'].includes(groupBy)) {
    throw new AppError('groupBy must be day or week', 400);
  }

  const period = normalizePeriod(from, to);
  const params = [period.from, period.to, groupBy];
  const scope = managerScope(reqUser, managerId, params);

  const result = await db.query(
    `SELECT
       date_trunc($3, c.created_at)::date AS period_date,
       COUNT(*)::int AS new_clients
     FROM clients c
     WHERE c.is_archived = FALSE
       AND c.created_at BETWEEN $1 AND $2
       ${scope}
     GROUP BY period_date
     ORDER BY period_date ASC`,
    params
  );

  return {
    period,
    groupBy,
    points: result.rows.map((row) => ({
      date: row.period_date,
      newClients: Number(row.new_clients),
    })),
  };
}

module.exports = {
  getDashboard,
  getFunnelConversion,
  getManagerProgress,
  getSourceEffectiveness,
  getNewClientsDynamics,
};
