import 'package:equatable/equatable.dart';

/// C01 — dashboard summary: asset status per asset type, sensors and IoTs.
class DashboardSummary extends Equatable {
  final List<AssetTypeCount> assetTypes;
  final AssetTypeCount total;
  final HealthCount sensors;
  final HealthCount iots;

  const DashboardSummary({
    required this.assetTypes,
    required this.total,
    required this.sensors,
    required this.iots,
  });

  @override
  List<Object?> get props => [assetTypes, total, sensors, iots];
}

/// Asset count by status, for one asset type or the total.
class AssetTypeCount extends Equatable {
  final String code;
  final String name;
  final int healthy;
  final int predictive;
  final int failure;
  final int total;

  const AssetTypeCount({
    required this.code,
    required this.name,
    required this.healthy,
    required this.predictive,
    required this.failure,
    required this.total,
  });

  @override
  List<Object?> get props => [code, name, healthy, predictive, failure, total];
}

/// Healthy / failed count of sensors or IoTs.
class HealthCount extends Equatable {
  final int healthy;
  final int failed;
  final int total;

  const HealthCount({required this.healthy, required this.failed, required this.total});

  @override
  List<Object?> get props => [healthy, failed, total];
}
