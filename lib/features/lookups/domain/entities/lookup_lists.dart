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
  const DivisionLookup({
    required this.code,
    required this.name,
    required this.zoneCode,
  });

  @override
  List<Object?> get props => [code, name, zoneCode];
}

/// B03 — a station and the division it belongs to.
class StationLookup extends Equatable {
  final String code;
  final String name;
  final String divisionCode;

  /// Zone of the station (B03 `zoneCode`); division codes repeat across
  /// zones (e.g. NGP in CR and SECR), so both are needed. Empty = not sent.
  final String zoneCode;

  const StationLookup({
    required this.code,
    required this.name,
    required this.divisionCode,
    this.zoneCode = '',
  });

  @override
  List<Object?> get props => [code, name, divisionCode, zoneCode];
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
  const CauseLookup({
    required this.code,
    required this.detail,
    required this.assetTypeCode,
  });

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

/// One search list (B01–B09). Each screen loads only the lists its filters
/// use, when it opens (`LookupsGate`).
enum LookupKind {
  zones, // B01
  divisions, // B02
  stations, // B03
  assetTypes, // B04
  assets, // B05
  alertTypes, // B06
  causes, // B07
  roomTypes, // B08
  assetMakes; // B09

  /// Zone ▸ Division ▸ Station: every filter bar needs these three.
  static const places = {zones, divisions, stations};
}

/// The search lists loaded so far.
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

  /// A list that was not loaded is empty.
  const LookupLists({
    this.zones = const [],
    this.divisions = const [],
    this.stations = const [],
    this.assetTypes = const [],
    this.assets = const [],
    this.alertTypes = const [],
    this.causes = const [],
    this.roomTypes = const [],
    this.assetMakes = const [],
  });

  /// These lists with the [kinds] lists taken from [other] (a new load).
  LookupLists merge(LookupLists other, Set<LookupKind> kinds) => LookupLists(
    zones: kinds.contains(LookupKind.zones) ? other.zones : zones,
    divisions: kinds.contains(LookupKind.divisions)
        ? other.divisions
        : divisions,
    stations: kinds.contains(LookupKind.stations) ? other.stations : stations,
    assetTypes: kinds.contains(LookupKind.assetTypes)
        ? other.assetTypes
        : assetTypes,
    assets: kinds.contains(LookupKind.assets) ? other.assets : assets,
    alertTypes: kinds.contains(LookupKind.alertTypes)
        ? other.alertTypes
        : alertTypes,
    causes: kinds.contains(LookupKind.causes) ? other.causes : causes,
    roomTypes: kinds.contains(LookupKind.roomTypes)
        ? other.roomTypes
        : roomTypes,
    assetMakes: kinds.contains(LookupKind.assetMakes)
        ? other.assetMakes
        : assetMakes,
  );

  @override
  List<Object?> get props => [
    zones,
    divisions,
    stations,
    assetTypes,
    assets,
    alertTypes,
    causes,
    roomTypes,
    assetMakes,
  ];
}
