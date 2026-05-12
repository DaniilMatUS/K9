import 'package:flutter/material.dart';
import '../models/reports.dart';
import '../services/api_service.dart';
import '../services/report_service.dart';

class ReportProvider extends ChangeNotifier {
  late final ReportService _service;
  DashboardStats? dashboardStats;
  ReportResult? currentReport;
  bool isLoading = false;
  String? error;

  ReportProvider(ApiService api) {
    _service = ReportService(api);
  }

  Future<void> loadDashboard() async {
    try {
      dashboardStats = await _service.dashboard();
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadReport(ReportType type, DateTime from, DateTime to) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      currentReport = await _service.fetchReport(type: type, from: from, to: to);
    } catch (e) {
      error = e.toString();
    }
    isLoading = false;
    notifyListeners();
  }

  Future<String> exportReport(ReportType type, String format, DateTime from, DateTime to) {
    return _service.export(type: type, format: format, from: from, to: to);
  }
}
