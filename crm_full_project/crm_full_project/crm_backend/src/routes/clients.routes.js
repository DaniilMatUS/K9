const router = require('express').Router();
const authMiddleware = require('../middleware/auth.middleware');
const clientsController = require('../controllers/clients.controller');

router.use(authMiddleware);

router.get('/', clientsController.listClients);
router.post('/', clientsController.createClient);
router.get('/:id', clientsController.getClient);
router.put('/:id', clientsController.updateClient);
router.delete('/:id', clientsController.archiveClient);
router.get('/:id/history', clientsController.getHistory);

module.exports = router;
