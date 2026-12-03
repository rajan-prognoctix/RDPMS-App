import 'package:equatable/equatable.dart';

// Search lists B01–B09 (API document §4). Only items inside the user's
// jurisdiction are returned.

/// B01 — a zone, e.g. NCR "North Central Railway".
class ZoneLookup extends Equatable {
  final String code;
  final String name;
  const ZoneLookup({required this.code, required this.name});

  @override
  List<Object?> get props => [code, name];
}

/// B02 — a division and the zone it belongs to.
class DivisionLookup extends Equatable {
  final String code;
  final String name;
  final String zoneCode;
  const DivisionLookup({required this.code, required this.name, required this.zoneCode});

  @override
  List<Object?> get props => [code, name, zoneCode];
}

/// B03 — a station and the division it belongs to.
class StationLookup extends Equatable {
  final String code;
  final String name;
  final String divisionCode;
  const StationLookup({required this.code, required this.name, required this.divisionCode});

  @override
  List<Object?> get props => [code, name, divisionCode];
}

/// B04 — an asset type (Annex A asset_type_code), e.g. EOP "Point Machine".
class AssetTypeLookup extends Equatable {
  final String code;
  final String name;
  const AssetTypeLookup({required this.code, required this.name});

  @override
  List<Object?> get props => [code, name];
}

/// B05 — an asset number of a station and asset type.
class AssetNumberLookup extends Equatable {
  final String stationCode;
  final String assetTypeCode;
  final String assetNumber;
  const AssetNumberLookup({
    required this.stationCode,
    required this.assetTypeCode,
    required this.assetNumber,
  });

  @override
  List<Object?> get props => [stationCode, assetTypeCode, assetNumber];
}

/// B06 — an alert type. `alert_type_code` is exactly "Failure" or
/// "Predictive" (signed spec).
class AlertTypeLookup extends Equatable {
  final String code;
  final String name;
  const AlertTypeLookup({required this.code, required this.name});

  @override
  List<Object?> get props => [code, name];
}

/// B07 — a cause code with its readable detail, per asset type.
class CauseLookup extends Equatable {
  final String code;
  final String detail;
  final String assetTypeCode;
  const CauseLookup({required this.code, required this.detail, required this.assetTypeCode});

  @override
  List<Object?> get props => [code, detail, assetTypeCode];
}

/// B08 — an equipment room type, e.g. RR "Relay room".
class RoomTypeLookup extends Equatable {
  final String code;
  final String name;
  const RoomTypeLookup({required this.code, required this.name});

  @override
  List<Object?> get props => [code, name];
}

/// B09 — a make of an asset type.
class AssetMakeLookup extends Equatable {
  final String assetTypeCode;
  final String make;
  const AssetMakeLookup({required this.assetTypeCode, required this.make});

  @override
  List<Object?> get props => [assetTypeCode, make];
}

/// All search lists together, loaded once after sign-in.
class LookupLists extends Equatable {
  final List<ZoneLookup> zones;
  final List<DivisionLookup> divisions;
  final List<StationLookup> stations;
  final List<AssetTypeLookup> assetTypes;
  final List<AssetNumberLookup> assets;
  final List<AlertTypeLookup> alertTypes;
  final List<CauseLookup> causes;
  final List<RoomTypeLookup> roomTypes;
  final List<AssetMakeLookup> assetMakes;

  const LookupLists({
    required this.zones,
    required this.divisions,
    required this.stations,
    required this.assetTypes,
    required this.assets,
    required this.alertTypes,
    required this.causes,
    required this.roomTypes,
    required this.assetMakes,
  });

  @override
  List<Object?> get props =>
      [zones, divisions, stations, assetTypes, assets, alertTypes, causes, roomTypes, assetMakes];
}
