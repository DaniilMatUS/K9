const db = require('../config/db');

async function listManagers(req, res, next) {
  try {
    const result = await db.query(
      `SELECT id, email, full_name, role, created_at
       FROM users
       WHERE role = 'manager'
       ORDER BY full_name ASC`,
      []
    );
    res.json({ data: result.rows });
  } catch (err) {
    next(err);
  }
}

module.exports = { listManagers };
