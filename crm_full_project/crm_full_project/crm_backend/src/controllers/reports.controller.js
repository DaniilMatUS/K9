const reportService = require('../services/report.service');
const exportService = require('../services/export.service');
const AppError = require('../utils/appError');

async function dashboard(req, res, next) {
  try {
    const data = await reportService.getDashboard(req.user);
    res.json({ data });
  } catch (err) {
    next(err);
  }
}

async function funnel(req, res, next) {
  try {
    const data = await reportService.getFunnelConversion({ reqUser: req.user, ...req.query });
    res.json({ data });
  } catch (err) {
    next(err);
  }
}

async function managerProgress(req, res, next) {
  try {
    const data = await reportService.getManagerProgress({ reqUser: req.user, ...req.query });
    res.json({ data });
  } catch (err) {
    next(err);
  }
}

async function sources(req, res, next) {
  try {
    const data = await reportService.getSourceEffectiveness({ reqUser: req.user, ...req.query });
    res.json({ data });
  } catch (err) {
    next(err);
  }
}

async function dynamics(req, res, next) {
  try {
    const data = await reportService.getNewClientsDynamics({ reqUser: req.user, ...req.query });
    res.json({ data });
  } catch (err) {
    next(err);
  }
}

async function exportReport(req, res, next) {
  try {
    const { type = 'funnel', format = 'csv' } = req.query;
    let data;

    if (type === 'funnel') data = await reportService.getFunnelConversion({ reqUser: req.user, ...req.query });
    else if (type === 'managerProgress') data = await reportService.getManagerProgress({ reqUser: req.user, ...req.query });
    else if (type === 'sources') data = await reportService.getSourceEffectiveness({ reqUser: req.user, ...req.query });
    else if (type === 'dynamics') data = await reportService.getNewClientsDynamics({ reqUser: req.user, ...req.query });
    else throw new AppError('Unknown report type', 400);

    const rows = exportService.flattenReport(type, data);
    const fileName = `crm_${type}_report.${format}`;

    if (format === 'csv') {
      res.setHeader('Content-Type', 'text/csv; charset=utf-8');
      res.setHeader('Content-Disposition', `attachment; filename="${fileName}"`);
      return res.send('\ufeff' + exportService.toCsv(rows));
    }

    if (format === 'xlsx') {
      const buffer = await exportService.toXlsxBuffer(rows);
      res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
      res.setHeader('Content-Disposition', `attachment; filename="${fileName}"`);
      return res.send(buffer);
    }

    if (format === 'pdf') {
      const buffer = await exportService.toPdfBuffer(`CRM report: ${type}`, rows);
      res.setHeader('Content-Type', 'application/pdf');
      res.setHeader('Content-Disposition', `attachment; filename="${fileName}"`);
      return res.send(buffer);
    }

    throw new AppError('Unsupported export format', 400);
  } catch (err) {
    next(err);
  }
}

module.exports = {
  dashboard,
  funnel,
  managerProgress,
  sources,
  dynamics,
  exportReport,
};
