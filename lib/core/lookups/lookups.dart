import '../mock/mock_data.dart';
import '../mock/mock_models.dart';

/// Search lists every filter reads (API B01–B09): zones ▸ divisions ▸
/// stations, alert types, asset types, asset numbers, cause codes, room types, makes.
///
/// They start with the mock lists and are replaced by the server's lists
/// after sign-in (`LookupsBloc`), which keeps them for
/// [AppConstants.lookupsMaxAge].
class Lookups {
  Lookups._();

  static List<Zone> zones = MockData.zones;
  static List<Asset> assets = MockData.assets;

  /// alert_type_code ("Failure" / "Predictive", B06) → name.
  static Map<String, String> alertTypeNames = const {'Failure': 'Failure', 'Predictive': 'Predictive'};

  /// asset_type_code → Annex A name.
  static Map<String, String> assetTypeNames = MockData.assetTypeNames;

  /// asset_type_code → cause_code list (Annex C).
  static Map<String, List<String>> causesByAssetType = MockData.causesByAssetType;

  /// cause_code → readable cause detail.
  static Map<String, String> causeDetails = const {};

  /// Equipment room type code → name.
  static Map<String, String> roomTypeNames = MockData.roomTypeNames;

  /// asset_type_code → makes.
  static Map<String, List<String>> makesByAssetType = const {};

  static String assetTypeName(String code) => assetTypeNames[code] ?? code;

  /// Back to the start-up lists (sign-out).
  static void reset() {
    zones = MockData.zones;
    assets = MockData.assets;
    alertTypeNames = const {'Failure': 'Failure', 'Predictive': 'Predictive'};
    assetTypeNames = MockData.assetTypeNames;
    causesByAssetType = MockData.causesByAssetType;
    causeDetails = const {};
    roomTypeNames = MockData.roomTypeNames;
    makesByAssetType = const {};
  }
}
