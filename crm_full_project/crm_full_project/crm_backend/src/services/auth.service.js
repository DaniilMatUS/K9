const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../config/db');
const AppError = require('../utils/appError');

function signToken(user) {
  return jwt.sign(
    { sub: user.id, email: user.email, role: user.role },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
  );
}

async function register({ email, password, fullName, role = 'manager' }) {
  if (!email || !password || !fullName) {
    throw new AppError('email, password and fullName are required', 400);
  }

  if (!['manager', 'admin'].includes(role)) {
    throw new AppError('Invalid role', 400);
  }

  const existing = await db.query('SELECT id FROM users WHERE email = $1', [email]);
  if (existing.rowCount > 0) {
    throw new AppError('Email already registered', 409);
  }

  // bcryptjs hash is callback-based, using hashSync for reliability with async/await flow
  const passwordHash = bcrypt.hashSync(password, 10);
  const result = await db.query(
    `INSERT INTO users (email, password_hash, full_name, role)
     VALUES ($1, $2, $3, $4)
     RETURNING id, email, role, full_name, created_at`,
    [email, passwordHash, fullName, role]
  );

  const user = result.rows[0];
  return { user, token: signToken(user) };
}

async function login({ email, password }) {
  if (!email || !password) {
    throw new AppError('email and password are required', 400);
  }

  const result = await db.query('SELECT * FROM users WHERE email = $1', [email]);
  if (result.rowCount === 0) {
    throw new AppError('Invalid email or password', 401);
  }

  const userRecord = result.rows[0];
  // bcryptjs compare is callback-based, using compareSync
  const isValid = bcrypt.compareSync(password, userRecord.password_hash);
  if (!isValid) {
    throw new AppError('Invalid email or password', 401);
  }

  const user = {
    id: userRecord.id,
    email: userRecord.email,
    role: userRecord.role,
    full_name: userRecord.full_name,
    created_at: userRecord.created_at,
  };

  return { user, token: signToken(user) };
}

module.exports = { register, login };
