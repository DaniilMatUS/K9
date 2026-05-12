enum ReportType { funnel, managerProgress, sources, dynamics }

extension ReportTypeExtension on ReportType {
  String get title {
    switch (this) {
      case ReportType.funnel:
        return 'Конверсия по этапам';
      case ReportType.managerProgress:
        return 'Прогресс менеджера';
      case ReportType.sources:
        return 'Источники привлечения';
      case ReportType.dynamics:
        return 'Динамика клиентов';
    }
  }

  String get apiValue {
    switch (this) {
      case ReportType.funnel:
        return 'funnel';
      case ReportType.managerProgress:
        return 'managerProgress';
      case ReportType.sources:
        return 'sources';
      case ReportType.dynamics:
        return 'dynamics';
    }
  }
}

class DashboardStats {
  final int newToday;
  final int activeDeals;
  final double monthConversion;

  const DashboardStats({
    required this.newToday,
    required this.activeDeals,
    required this.monthConversion,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      newToday: json['newToday'] ?? 0,
      activeDeals: json['activeDeals'] ?? 0,
      monthConversion: (json['monthConversion'] ?? 0).toDouble(),
    );
  }
}

class ReportResult {
  final Map<String, dynamic> raw;

  const ReportResult(this.raw);

  List<dynamic> get rows {
    if (raw['stages'] is List) return raw['stages'];
    if (raw['managers'] is List) return raw['managers'];
    if (raw['sources'] is List) return raw['sources'];
    if (raw['points'] is List) return raw['points'];
    return const [];
  }
}
