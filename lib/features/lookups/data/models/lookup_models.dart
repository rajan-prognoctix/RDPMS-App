import '../../../../core/mock/mock_data.dart';
import '../../domain/entities/lookup_lists.dart';

// Search lists B01–B09 (API document §4). Each list is an array of these
// items; only items inside the user's jurisdiction are returned.

/// B01 — `{ "code": "NCR", "name": "North Central Railway" }`
class ZoneModel extends ZoneLookup {
  const ZoneModel({required super.code, required super.name});

  factory ZoneModel.fromJson(Map<String, dynamic> json) =>
      ZoneModel(code: json['code'] ?? '', name: json['name'] ?? '');

  static List<ZoneModel> mockList() => [
    for (final z in MockData.zones)
      ZoneModel.fromJson({'code': z.zc, 'name': z.name}),
  ];
}

/// B02 — `{ "code": "PRYG", "name": "Prayagraj", "zoneCode": "NCR" }`
class DivisionModel extends DivisionLookup {
  const DivisionModel({
    required super.code,
    required super.name,
    required super.zoneCode,
  });

  factory DivisionModel.fromJson(Map<String, dynamic> json) => DivisionModel(
    code: json['code'] ?? '',
    name: json['name'] ?? '',
    zoneCode: json['zoneCode'] ?? '',
  );

  static List<DivisionModel> mockList() => [
    for (final z in MockData.zones)
      for (final d in z.divisions)
        DivisionModel.fromJson({
          'code': d.dc,
          'name': d.name,
          'zoneCode': z.zc,
        }),
  ];
}

/// B03 — `{ "code": "LKO", "name": "Lucknow", "divisionCode": "LKO",
/// "zoneCode": "NR" }`
class StationModel extends StationLookup {
  const StationModel({
    required super.code,
    required super.name,
    required super.divisionCode,
    super.zoneCode,
  });

  factory StationModel.fromJson(Map<String, dynamic> json) => StationModel(
    code: json['code'] ?? '',
    name: json['name'] ?? '',
    divisionCode: json['divisionCode'] ?? '',
    zoneCode: json['zoneCode'] ?? '',
  );

  static List<StationModel> mockList() => [
    for (final z in MockData.zones)
      for (final d in z.divisions)
        for (final s in d.stations)
          StationModel.fromJson({
            'code': s.sc,
            'name': s.name,
            'divisionCode': d.dc,
            'zoneCode': z.zc,
          }),
  ];
}

/// B04 — `{ "code": "EOP", "name": "Point Machine" }` (Annex A asset_type_code)
class AssetTypeModel extends AssetTypeLookup {
  const AssetTypeModel({required super.code, required super.name});

  factory AssetTypeModel.fromJson(Map<String, dynamic> json) =>
      AssetTypeModel(code: json['code'] ?? '', name: json['name'] ?? '');

  static List<AssetTypeModel> mockList() => [
    for (final e in MockData.assetTypeNames.entries)
      AssetTypeModel.fromJson({'code': e.key, 'name': e.value}),
  ];
}

/// B05 — `{ "stationCode": "PRYJ", "assetTypeCode": "EOP", "assetNumber": "P-101A" }`
class AssetNumberModel extends AssetNumberLookup {
  const AssetNumberModel({
    required super.stationCode,
    required super.assetTypeCode,
    required super.assetNumber,
  });

  factory AssetNumberModel.fromJson(Map<String, dynamic> json) =>
      AssetNumberModel(
        stationCode: json['stationCode'] ?? '',
        assetTypeCode: json['assetTypeCode'] ?? '',
        assetNumber: json['assetNumber'] ?? '',
      );

  static List<AssetNumberModel> mockList() => [
    for (final a in MockData.assets)
      AssetNumberModel.fromJson({
        'stationCode': a.sc,
        'assetTypeCode': a.assetTypeCode,
        'assetNumber': a.assetNumberCode,
      }),
  ];
}

/// B06 — `{ "code": "Failure", "name": "Failure" }`.
///
/// `alert_type_code` is exactly "Failure" or "Predictive" (signed spec). The
/// backend document shows `"FAILURE"` / `"PREDICTIVE"`; the spec wins, so the
/// mock list uses the spec values.
class AlertTypeModel extends AlertTypeLookup {
  const AlertTypeModel({required super.code, required super.name});

  factory AlertTypeModel.fromJson(Map<String, dynamic> json) =>
      AlertTypeModel(code: json['code'] ?? '', name: json['name'] ?? '');

  static List<AlertTypeModel> mockList() => [
    AlertTypeModel.fromJson({'code': 'Failure', 'name': 'Failure'}),
    AlertTypeModel.fromJson({'code': 'Predictive', 'name': 'Predictive'}),
  ];
}

/// B07 — `{ "code": "PT-OBS", "detail": "Obstruction", "assetTypeCode": "EOP" }`
class CauseModel extends CauseLookup {
  const CauseModel({
    required super.code,
    required super.detail,
    required super.assetTypeCode,
  });

  factory CauseModel.fromJson(Map<String, dynamic> json) => CauseModel(
    code: json['code'] ?? '',
    detail: json['detail'] ?? '',
    assetTypeCode: json['assetTypeCode'] ?? '',
  );

  static List<CauseModel> mockList() => [
    for (final e in MockData.causesByAssetType.entries)
      for (final cause in e.value)
        CauseModel.fromJson({
          'code': cause,
          'detail': cause,
          'assetTypeCode': e.key,
        }),
  ];
}

/// B08 — `{ "code": "RR", "name": "Relay room" }`
class RoomTypeModel extends RoomTypeLookup {
  const RoomTypeModel({required super.code, required super.name});

  factory RoomTypeModel.fromJson(Map<String, dynamic> json) =>
      RoomTypeModel(code: json['code'] ?? '', name: json['name'] ?? '');

  static List<RoomTypeModel> mockList() => [
    for (final e in MockData.roomTypeNames.entries)
      RoomTypeModel.fromJson({'code': e.key, 'name': e.value}),
  ];
}

/// B09 — `{ "assetTypeCode": "EOP", "make": "..." }`
class AssetMakeModel extends AssetMakeLookup {
  const AssetMakeModel({required super.assetTypeCode, required super.make});

  factory AssetMakeModel.fromJson(Map<String, dynamic> json) => AssetMakeModel(
    assetTypeCode: json['assetTypeCode'] ?? '',
    make: json['make'] ?? '',
  );

  static List<AssetMakeModel> mockList() => [
    for (final make in {
      for (final a in MockData.assets) '${a.assetTypeCode}|${a.make}',
    })
      AssetMakeModel.fromJson({
        'assetTypeCode': make.split('|').first,
        'make': make.split('|').last,
      }),
  ];
}
