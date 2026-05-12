const router = require('express').Router();
const authMiddleware = require('../middleware/auth.middleware');
const requireRole = require('../middleware/role.middleware');
const usersController = require('../controllers/users.controller');

router.get('/managers', authMiddleware, requireRole('admin'), usersController.listManagers);

module.exports = router;
