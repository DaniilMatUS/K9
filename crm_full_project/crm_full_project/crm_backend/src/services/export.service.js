const ExcelJS = require('exceljs');
const PDFDocument = require('pdfkit');

function flattenReport(type, data) {
  if (type === 'funnel') {
    return data.stages.map((row) => ({
      report: 'Конверсия по этапам воронки',
      status: row.status,
      count: row.count,
      share_percent: row.share,
      lead_to_customer_conversion: data.leadToCustomerConversion,
    }));
  }

  if (type === 'managerProgress') {
    return data.managers.map((row) => ({
      report: 'Прогресс менеджера',
      manager: row.managerName,
      new_clients: row.newClients,
      successful_deals: row.successfulDeals,
      avg_deal_days: row.avgDealDays ?? '',
      conversion_percent: row.conversion,
      rating: row.rating,
    }));
  }

  if (type === 'sources') {
    return data.sources.map((row) => ({
      report: 'Эффективность источников',
      source: row.source,
      total: row.total,
      customers: row.customers,
      conversion_percent: row.conversion,
    }));
  }

  if (type === 'dynamics') {
    return data.points.map((row) => ({
      report: 'Динамика новых клиентов',
      date: row.date,
      new_clients: row.newClients,
    }));
  }

  return [];
}

function toCsv(rows) {
  if (!rows.length) return '';
  const headers = Object.keys(rows[0]);
  const escape = (value) => {
    const s = String(value ?? '');
    return `"${s.replace(/"/g, '""')}"`;
  };
  return [headers.join(','), ...rows.map((row) => headers.map((h) => escape(row[h])).join(','))].join('\n');
}

async function toXlsxBuffer(rows) {
  const workbook = new ExcelJS.Workbook();
  const sheet = workbook.addWorksheet('Report');

  if (rows.length) {
    sheet.columns = Object.keys(rows[0]).map((key) => ({ header: key, key, width: 24 }));
    rows.forEach((row) => sheet.addRow(row));
    sheet.getRow(1).font = { bold: true };
  } else {
    sheet.addRow(['Нет данных']);
  }

  return workbook.xlsx.writeBuffer();
}

function toPdfBuffer(title, rows) {
  return new Promise((resolve) => {
    const doc = new PDFDocument({ margin: 40 });
    const chunks = [];
    doc.on('data', (chunk) => chunks.push(chunk));
    doc.on('end', () => resolve(Buffer.concat(chunks)));

    doc.fontSize(18).text(title, { align: 'center' });
    doc.moveDown();

    if (!rows.length) {
      doc.fontSize(12).text('Нет данных за выбранный период.');
    } else {
      rows.forEach((row, index) => {
        doc.fontSize(12).text(`${index + 1}. ${JSON.stringify(row)}`);
        doc.moveDown(0.4);
      });
    }

    doc.end();
  });
}

module.exports = { flattenReport, toCsv, toXlsxBuffer, toPdfBuffer };
