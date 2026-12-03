import '../../domain/entities/dashboard_summary.dart';

/// C01 — dashboard summary (POST /dashboard/summary).
class DashboardSummaryModel extends DashboardSummary {
  const DashboardSummaryModel({
    required super.assetTypes,
    required super.total,
    required super.sensors,
    required super.iots,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      assetTypes: (json['assetTypes'] as List? ?? [])
          .map((e) => AssetTypeCountModel.fromJson(e))
          .toList(),
      total: AssetTypeCountModel.fromJson(json['total'] ?? {}),
      sensors: HealthCountModel.fromJson(json['sensors'] ?? {}),
      iots: HealthCountModel.fromJson(json['iots'] ?? {}),
    );
  }

  /// Mock reply, in the same shape as the API document.
  factory DashboardSummaryModel.mock() => DashboardSummaryModel.fromJson(const {
        'assetTypes': [
          {'code': 'EOP', 'name': 'Point Machine', 'healthy': 50, 'predictive': 10, 'failure': 5, 'total': 65},
          {'code': 'DCT', 'name': 'DC Track Circuit', 'healthy': 40, 'predictive': 7, 'failure': 4, 'total': 51},
          {'code': 'LED', 'name': 'Main Signal', 'healthy': 45, 'predictive': 10, 'failure': 6, 'total': 61},
          {'code': 'MSE', 'name': 'MSDAC - Eldyne', 'healthy': 55, 'predictive': 10, 'failure': 8, 'total': 73},
          {'code': 'ELC', 'name': 'Electrical Level Crossing Gate', 'healthy': 10, 'predictive': 2, 'failure': 1, 'total': 13},
          {'code': 'IPS', 'name': 'Integrated Power Supply', 'healthy': 30, 'predictive': 5, 'failure': 2, 'total': 37},
        ],
        'total': {'healthy': 230, 'predictive': 44, 'failure': 26, 'total': 300},
        'sensors': {'healthy': 480, 'failed': 20, 'total': 500},
        'iots': {'healthy': 48, 'failed': 2, 'total': 50},
      });
}

/// Asset count by status, for one asset type or the total.
class AssetTypeCountModel extends AssetTypeCount {
  const AssetTypeCountModel({
    required super.code,
    required super.name,
    required super.healthy,
    required super.predictive,
    required super.failure,
    required super.total,
  });

  factory AssetTypeCountModel.fromJson(Map<String, dynamic> json) {
    return AssetTypeCountModel(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      healthy: json['healthy'] ?? 0,
      predictive: json['predictive'] ?? 0,
      failure: json['failure'] ?? 0,
      total: json['total'] ?? 0,
    );
  }
}

/// Healthy / failed count of sensors or IoTs.
class HealthCountModel extends HealthCount {
  const HealthCountModel({required super.healthy, required super.failed, required super.total});

  factory HealthCountModel.fromJson(Map<String, dynamic> json) {
    return HealthCountModel(
      healthy: json['healthy'] ?? 0,
      failed: json['failed'] ?? 0,
      total: json['total'] ?? 0,
    );
  }
}
