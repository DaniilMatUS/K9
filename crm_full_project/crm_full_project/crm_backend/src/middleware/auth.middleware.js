const jwt = require('jsonwebtoken');
const db = require('../config/db');
const AppError = require('../utils/appError');

async function authMiddleware(req, res, next) {
  try {
    const header = req.headers.authorization;
    if (!header || !header.startsWith('Bearer ')) {
      throw new AppError('Authorization token is required', 401);
    }

    const token = header.replace('Bearer ', '');
    const payload = jwt.verify(token, process.env.JWT_SECRET);

    const result = await db.query(
      'SELECT id, email, role, full_name, created_at FROM users WHERE id = $1',
      [payload.sub]
    );

    if (result.rowCount === 0) {
      throw new AppError('User not found', 401);
    }

    req.user = result.rows[0];
    next();
  } catch (err) {
    if (err.name === 'JsonWebTokenError' || err.name === 'TokenExpiredError') {
      return next(new AppError('Invalid or expired token', 401));
    }
    next(err);
  }
}

module.exports = authMiddleware;
