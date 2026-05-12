const router = require('express').Router();
const authMiddleware = require('../middleware/auth.middleware');
const reportsController = require('../controllers/reports.controller');

router.use(authMiddleware);

router.get('/dashboard', reportsController.dashboard);
router.get('/funnel', reportsController.funnel);
router.get('/manager-progress', reportsController.managerProgress);
router.get('/sources', reportsController.sources);
router.get('/dynamics', reportsController.dynamics);
router.get('/export', reportsController.exportReport);

module.exports = router;
