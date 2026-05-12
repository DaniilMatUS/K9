const AppError = require('../utils/appError');

function requireRole(...roles) {
  return (req, res, next) => {
    if (!req.user) {
      return next(new AppError('Authentication required', 401));
    }
    if (!roles.includes(req.user.role)) {
      return next(new AppError('Not enough permissions', 403));
    }
    next();
  };
}

module.exports = requireRole;
