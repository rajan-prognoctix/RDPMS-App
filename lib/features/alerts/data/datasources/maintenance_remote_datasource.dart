import '../../../../core/mock/mock_data.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/mock_api.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/utils/date_formats.dart';
import '../models/alert_request_models.dart';
import '../models/maintenance_entry_model.dart';

/// E01–E03: maintenance mode.
abstract class MaintenanceRemoteDataSource {
  Future<List<MaintenanceEntryModel>> getActive(SearchFilterRequest request);
  Future<MaintenanceEntryModel> activate(MaintenanceRequestModel request);
  Future<void> clear(String id);
}

class MaintenanceRemoteDataSourceImpl implements MaintenanceRemoteDataSource {
  final ApiClient client;
  MaintenanceRemoteDataSourceImpl(this.client);

  @override
  Future<List<MaintenanceEntryModel>> getActive(SearchFilterRequest request) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.maintenanceActive, data: request.toJson());
          return MaintenanceEntryModel.listFromJson(data);
        },
        mock: MaintenanceEntryModel.mock,
      );

  @override
  Future<MaintenanceEntryModel> activate(MaintenanceRequestModel request) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.maintenance, data: request.toJson());
          return MaintenanceEntryModel.fromJson(data);
        },
        mock: () => _mockActivate(request),
      );

  @override
  Future<void> clear(String id) => callApi(
        api: () => client.post(ApiEndpoints.maintenanceClear(id)),
        mock: () => MaintenanceEntryModel.mockJson.removeWhere((m) => m['id'] == id),
      );

  /// While mocking: adds the entry to the top of the mock list, or changes the
  /// period of the same asset and keeps its id (as E02 does).
  MaintenanceEntryModel _mockActivate(MaintenanceRequestModel request) {
    final list = MaintenanceEntryModel.mockJson;
    final same = list
        .where((m) => m['station'] == request.station && m['assetNumber'] == request.assetNumber)
        .firstOrNull;
    final asset = MockData.assets
        .where((a) => a.sc == request.station && a.assetNumberCode == request.assetNumber)
        .firstOrNull;
    final json = <String, dynamic>{
      'id': same?['id'] ?? 'MM-${DateTime.now().millisecondsSinceEpoch}',
      'zone': asset?.zc ?? '',
      'division': asset?.dc ?? '',
      'station': request.station,
      'assetTypeCode': asset?.assetTypeCode ?? '',
      'assetTypeName': MockData.assetTypeName(asset?.assetTypeCode ?? ''),
      'assetNumber': request.assetNumber,
      'from': DateFormats.api(request.from),
      'to': DateFormats.api(request.to),
      'setBy': 'ESM Demo Maintainer',
    };
    list
      ..remove(same)
      ..insert(0, json);
    return MaintenanceEntryModel.fromJson(json);
  }
}
