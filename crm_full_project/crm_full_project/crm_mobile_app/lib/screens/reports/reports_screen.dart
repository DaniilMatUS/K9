import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/reports.dart';
import '../../providers/report_provider.dart';
import '../../utils/app_constants.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  ReportType _type = ReportType.funnel;
  late DateTime _from;
  late DateTime _to;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _from = DateTime(now.year, now.month, 1);
    _to = now;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() => context.read<ReportProvider>().loadReport(_type, _from, _to);

  Future<void> _pickPeriod() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(DateTime.now().year - 5),
      lastDate: DateTime(DateTime.now().year + 1),
      initialDateRange: DateTimeRange(start: _from, end: _to),
    );
    if (picked != null) {
      setState(() {
        _from = picked.start;
        _to = picked.end;
      });
      await _load();
    }
  }

  Future<void> _export(String format) async {
    try {
      final path = await context.read<ReportProvider>().exportReport(_type, format, _from, _to);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Файл сохранён: $path')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReportProvider>();
    final periodText = '${DateFormat('dd.MM.yyyy').format(_from)} — ${DateFormat('dd.MM.yyyy').format(_to)}';
    return Scaffold(
      appBar: AppBar(title: const Text('Отчёты')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<ReportType>(
            value: _type,
            decoration: const InputDecoration(labelText: 'Тип отчёта'),
            items: ReportType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.title))).toList(),
            onChanged: (v) async {
              if (v == null) return;
              setState(() => _type = v);
              await _load();
            },
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Период'),
            subtitle: Text(periodText),
            trailing: const Icon(Icons.date_range),
            onTap: _pickPeriod,
          ),
          Row(
            children: [
              Expanded(child: OutlinedButton(onPressed: () => _export('csv'), child: const Text('CSV'))),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton(onPressed: () => _export('xlsx'), child: const Text('Excel'))),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton(onPressed: () => _export('pdf'), child: const Text('PDF'))),
            ],
          ),
          const SizedBox(height: 16),
          if (provider.isLoading) const Center(child: CircularProgressIndicator()),
          if (provider.error != null) Text(provider.error!, style: const TextStyle(color: Colors.red)),
          if (!provider.isLoading && provider.currentReport != null) _ReportBody(type: _type, report: provider.currentReport!),
        ],
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  final ReportType type;
  final ReportResult report;
  const _ReportBody({required this.type, required this.report});

  @override
  Widget build(BuildContext context) {
    if (type == ReportType.dynamics) return _DynamicsChart(rows: report.rows);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: report.rows.map((row) => Card(
        child: ListTile(
          title: Text(_title(row)),
          subtitle: Text(_subtitle(row)),
        ),
      )).toList(),
    );
  }

  String _title(dynamic row) {
    if (type == ReportType.funnel) return AppConstants.statuses[row['status']] ?? row['status'].toString();
    if (type == ReportType.managerProgress) return row['managerName'].toString();
    if (type == ReportType.sources) return AppConstants.sources[row['source']] ?? row['source'].toString();
    return row['date'].toString();
  }

  String _subtitle(dynamic row) {
    if (type == ReportType.funnel) return 'Количество: ${row['count']}, доля: ${row['share']}%';
    if (type == ReportType.managerProgress) return 'Новые: ${row['newClients']}, сделки: ${row['successfulDeals']}, среднее время: ${row['avgDealDays'] ?? '—'} дней, рейтинг: ${row['rating']}';
    if (type == ReportType.sources) return 'Всего: ${row['total']}, клиентов: ${row['customers']}, конверсия: ${row['conversion']}%';
    return 'Новые клиенты: ${row['newClients']}';
  }
}

class _DynamicsChart extends StatelessWidget {
  final List<dynamic> rows;
  const _DynamicsChart({required this.rows});

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const Text('Нет данных для графика');
    final spots = <FlSpot>[];
    for (var i = 0; i < rows.length; i++) {
      spots.add(FlSpot(i.toDouble(), (rows[i]['newClients'] as num).toDouble()));
    }
    return SizedBox(
      height: 260,
      child: LineChart(
        LineChartData(
          lineBarsData: [LineChartBarData(spots: spots, isCurved: true)],
          titlesData: const FlTitlesData(rightTitles: AxisTitles(), topTitles: AxisTitles()),
          gridData: const FlGridData(show: true),
          borderData: FlBorderData(show: true),
        ),
      ),
    );
  }
}
