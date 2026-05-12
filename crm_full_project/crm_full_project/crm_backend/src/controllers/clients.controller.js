const clientService = require('../services/client.service');

async function listClients(req, res, next) {
  try {
    const data = await clientService.listClients({
      reqUser: req.user,
      search: req.query.search,
      status: req.query.status,
      source: req.query.source,
      managerId: req.query.managerId,
      includeArchived: req.query.includeArchived === 'true',
    });
    res.json({ data });
  } catch (err) {
    next(err);
  }
}

async function getClient(req, res, next) {
  try {
    const data = await clientService.getClientById(req.params.id, req.user);
    res.json({ data });
  } catch (err) {
    next(err);
  }
}

async function createClient(req, res, next) {
  try {
    const data = await clientService.createClient(req.body, req.user);
    res.status(201).json({ data });
  } catch (err) {
    next(err);
  }
}

async function updateClient(req, res, next) {
  try {
    const data = await clientService.updateClient(req.params.id, req.body, req.user);
    res.json({ data });
  } catch (err) {
    next(err);
  }
}

async function archiveClient(req, res, next) {
  try {
    await clientService.archiveClient(req.params.id, req.user);
    res.status(204).send();
  } catch (err) {
    next(err);
  }
}

async function getHistory(req, res, next) {
  try {
    const data = await clientService.getStatusHistory(req.params.id, req.user);
    res.json({ data });
  } catch (err) {
    next(err);
  }
}

module.exports = {
  listClients,
  getClient,
  createClient,
  updateClient,
  archiveClient,
  getHistory,
};
