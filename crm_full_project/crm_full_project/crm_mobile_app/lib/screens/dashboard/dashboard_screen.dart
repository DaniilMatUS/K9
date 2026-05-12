import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/report_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<ReportProvider>().loadDashboard());
  }

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<ReportProvider>().dashboardStats;
    return Scaffold(
      appBar: AppBar(title: const Text('Дашборд')),
      body: RefreshIndicator(
        onRefresh: () => context.read<ReportProvider>().loadDashboard(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _StatCard(title: 'Новые клиенты сегодня', value: '${stats?.newToday ?? 0}', icon: Icons.today),
            _StatCard(title: 'Активные сделки', value: '${stats?.activeDeals ?? 0}', icon: Icons.handshake),
            _StatCard(title: 'Конверсия за месяц', value: '${stats?.monthConversion.toStringAsFixed(2) ?? '0'}%', icon: Icons.trending_up),
            const SizedBox(height: 16),
            const Text('CRM показывает краткий прогресс привлечения клиентов и помогает отслеживать этапы воронки продаж.'),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  const _StatCard({required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, size: 36),
            const SizedBox(width: 16),
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}
