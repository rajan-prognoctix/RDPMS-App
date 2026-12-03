import '../../domain/entities/asset_utilization.dart';

/// J02 — one Asset Utilization row (POST /assets/utilization): number of
/// operations of one asset in the period. The server sends most first.
class AssetUtilizationModel extends AssetUtilization {
  const AssetUtilizationModel({
    required super.zone,
    required super.division,
    required super.station,
    required super.assetTypeName,
    required super.assetNumber,
    required super.operations,
  });

  factory AssetUtilizationModel.fromJson(Map<String, dynamic> json) {
    return AssetUtilizationModel(
      zone: json['zone'] ?? '',
      division: json['division'] ?? '',
      station: json['station'] ?? '',
      assetTypeName: json['assetTypeName'] ?? '',
      assetNumber: json['assetNumber'] ?? '',
      operations: json['operations'] ?? 0,
    );
  }

  /// Reads the reply array.
  static List<AssetUtilizationModel> listFromJson(dynamic data) =>
      (data as List).map((e) => AssetUtilizationModel.fromJson(e)).toList();

  /// Mock reply, in the same shape as the API document.
  static List<AssetUtilizationModel> mock() => listFromJson(const <Map<String, dynamic>>[
        {'zone': 'NR', 'division': 'LKO', 'station': 'LKO', 'assetTypeName': 'Point Machine', 'assetNumber': 'PT-11', 'operations': 301},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'MJA', 'assetTypeName': 'Point Machine', 'assetNumber': 'PT-201', 'operations': 210},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'assetTypeName': 'Point Machine', 'assetNumber': 'PT-101', 'operations': 184},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'assetTypeName': 'Point Machine', 'assetNumber': 'PT-102', 'operations': 162},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'assetTypeName': 'Point Machine', 'assetNumber': 'PT-103', 'operations': 97},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'MJA', 'assetTypeName': 'Electrical Level Crossing Gate', 'assetNumber': 'LC-41', 'operations': 76},
      ]);
}
