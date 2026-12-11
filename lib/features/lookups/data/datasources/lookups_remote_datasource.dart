import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/mock_api.dart';
import '../models/lookup_models.dart';

/// B01–B09 — search lists. The app loads each list once for the user's whole
/// jurisdiction: where the gateway requires a query parameter, `ALL` is sent
/// (the server still returns only items inside the user's jurisdiction).
abstract class LookupsRemoteDataSource {
  Future<List<ZoneModel>> getZones();
  Future<List<DivisionModel>> getDivisions();
  Future<List<StationModel>> getStations();
  Future<List<AssetTypeModel>> getAssetTypes();
  Future<List<AssetNumberModel>> getAssets();
  Future<List<AlertTypeModel>> getAlertTypes();
  Future<List<CauseModel>> getCauses();
  Future<List<RoomTypeModel>> getRoomTypes();
  Future<List<AssetMakeModel>> getAssetMakes();
}

class LookupsRemoteDataSourceImpl implements LookupsRemoteDataSource {
  final ApiClient client;
  LookupsRemoteDataSourceImpl(this.client);

  /// Query value for "every item".
  static const _all = 'ALL';

  /// GET [path] and parse each item of the returned array with [fromJson].
  Future<List<T>> _getList<T>(
    String path,
    T Function(Map<String, dynamic>) fromJson,
    List<T> Function() mock, {
    Map<String, dynamic>? query,
  }) => callApi(
    api: () async {
      final data = await client.get(path, query: query);
      return (data as List).map((e) => fromJson(e)).toList();
    },
    mock: mock,
  );

  @override
  Future<List<ZoneModel>> getZones() =>
      _getList(ApiEndpoints.zones, ZoneModel.fromJson, ZoneModel.mockList);

  @override
  Future<List<DivisionModel>> getDivisions() => _getList(
    ApiEndpoints.divisions,
    DivisionModel.fromJson,
    DivisionModel.mockList,
    query: const {'zone': _all},
  );

  @override
  Future<List<StationModel>> getStations() => _getList(
    ApiEndpoints.stations,
    StationModel.fromJson,
    StationModel.mockList,
    query: const {'zone': _all, 'division': _all},
  );

  @override
  Future<List<AssetTypeModel>> getAssetTypes() => _getList(
    ApiEndpoints.assetTypes,
    AssetTypeModel.fromJson,
    AssetTypeModel.mockList,
  );

  @override
  Future<List<AssetNumberModel>> getAssets() => _getList(
    ApiEndpoints.assets,
    AssetNumberModel.fromJson,
    AssetNumberModel.mockList,
    query: const {'station': _all, 'assetType': _all},
  );

  @override
  Future<List<AlertTypeModel>> getAlertTypes() => _getList(
    ApiEndpoints.alertTypes,
    AlertTypeModel.fromJson,
    AlertTypeModel.mockList,
  );

  @override
  Future<List<CauseModel>> getCauses() => _getList(
    ApiEndpoints.causes,
    CauseModel.fromJson,
    CauseModel.mockList,
    query: const {'assetType': _all},
  );

  @override
  Future<List<RoomTypeModel>> getRoomTypes() => _getList(
    ApiEndpoints.roomTypes,
    RoomTypeModel.fromJson,
    RoomTypeModel.mockList,
  );

  @override
  Future<List<AssetMakeModel>> getAssetMakes() => _getList(
    ApiEndpoints.assetMakes,
    AssetMakeModel.fromJson,
    AssetMakeModel.mockList,
    query: const {'station': _all},
  );
}
