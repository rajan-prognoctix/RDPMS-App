import '../../domain/entities/asset_detail.dart';

/// J01 — one Asset Detail row (POST /assets/detail): number of assets of one
/// type and make. A combined field comes back as "-----".
class AssetDetailModel extends AssetDetail {
  const AssetDetailModel({
    required super.zone,
    required super.division,
    required super.station,
    required super.assetTypeName,
    required super.make,
    required super.count,
  });

  factory AssetDetailModel.fromJson(Map<String, dynamic> json) {
    return AssetDetailModel(
      zone: json['zone'] ?? '',
      division: json['division'] ?? '',
      station: json['station'] ?? '',
      assetTypeName: json['assetTypeName'] ?? '',
      make: json['make'] ?? '',
      count: json['count'] ?? 0,
    );
  }

  /// Reads the reply array.
  static List<AssetDetailModel> listFromJson(dynamic data) =>
      (data as List).map((e) => AssetDetailModel.fromJson(e)).toList();

  /// Mock reply, in the same shape as the API document.
  static List<AssetDetailModel> mock() => listFromJson(const <Map<String, dynamic>>[
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'assetTypeName': 'Point Machine', 'make': 'ABC', 'count': 2},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'assetTypeName': 'Point Machine', 'make': 'DEF', 'count': 1},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'assetTypeName': 'DC Track Circuit', 'make': 'GHI', 'count': 2},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'assetTypeName': 'Main Signal', 'make': 'JKL', 'count': 1},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'assetTypeName': 'Calling On Signal', 'make': 'JKL', 'count': 1},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'assetTypeName': 'Integrated Power Supply', 'make': 'MNO', 'count': 1},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'MJA', 'assetTypeName': 'Point Machine', 'make': 'ABC', 'count': 1},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'MJA', 'assetTypeName': 'DC Track Circuit', 'make': 'GHI', 'count': 1},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'MJA', 'assetTypeName': 'Electrical Level Crossing Gate', 'make': 'PQR', 'count': 1},
        {'zone': 'NR', 'division': 'LKO', 'station': 'LKO', 'assetTypeName': 'Point Machine', 'make': 'DEF', 'count': 1},
        {'zone': 'NR', 'division': 'LKO', 'station': 'LKO', 'assetTypeName': 'MSDAC - Eldyne', 'make': 'Eldyne', 'count': 1},
        {'zone': 'NR', 'division': 'LKO', 'station': 'BBK', 'assetTypeName': 'Main Signal', 'make': 'JKL', 'count': 1},
        {'zone': 'NER', 'division': 'LJN', 'station': 'LJN', 'assetTypeName': 'DC Track Circuit', 'make': 'GHI', 'count': 1},
      ]);
}
