import '../models/reports.dart';
import 'api_service.dart';

class ReportService {
  final ApiService api;
  ReportService(this.api);

  Future<DashboardStats> dashboard() async {
    final json = await api.get('/reports/dashboard');
    return DashboardStats.fromJson(json['data']);
  }

  Future<ReportResult> fetchReport({
    required ReportType type,
    required DateTime from,
    required DateTime to,
    String groupBy = 'day',
  }) async {
    final endpoint = switch (type) {
      ReportType.funnel => '/reports/funnel',
      ReportType.managerProgress => '/reports/manager-progress',
      ReportType.sources => '/reports/sources',
      ReportType.dynamics => '/reports/dynamics',
    };

    final json = await api.get(endpoint, {
      'from': from.toIso8601String(),
      'to': to.toIso8601String(),
      'groupBy': groupBy,
    });
    return ReportResult(json['data']);
  }

  Future<String> export({
    required ReportType type,
    required String format,
    required DateTime from,
    required DateTime to,
  }) {
    final fileName = 'crm_${type.apiValue}_report.$format';
    return api.download('/reports/export', {
      'type': type.apiValue,
      'format': format,
      'from': from.toIso8601String(),
      'to': to.toIso8601String(),
    }, fileName);
  }
}
