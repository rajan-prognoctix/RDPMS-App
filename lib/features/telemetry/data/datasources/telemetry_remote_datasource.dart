import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/mock_api.dart';
import '../../../../core/network/search_filter_request.dart';
import '../models/parameter_def_model.dart';
import '../models/telemetry_history_model.dart';
import '../models/telemetry_live_model.dart';

abstract class TelemetryRemoteDataSource {
  Future<TelemetryLiveModel> getLive(SearchFilterRequest request);
  Future<TelemetryHistoryModel> getHistory(SearchFilterRequest request);
  Future<List<ParameterDefModel>> getParameters(String assetType);
}

class TelemetryRemoteDataSourceImpl implements TelemetryRemoteDataSource {
  final ApiClient client;
  TelemetryRemoteDataSourceImpl(this.client);

  @override
  Future<TelemetryLiveModel> getLive(SearchFilterRequest request) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.telemetryLive, data: request.toJson());
          return TelemetryLiveModel.fromJson(data);
        },
        mock: () => TelemetryLiveModel.mock(request),
      );

  @override
  Future<TelemetryHistoryModel> getHistory(SearchFilterRequest request) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.telemetryHistory, data: request.toJson());
          return TelemetryHistoryModel.fromJson(data);
        },
        mock: () => TelemetryHistoryModel.mock(request),
      );

  @override
  Future<List<ParameterDefModel>> getParameters(String assetType) => callApi(
        api: () async {
          final data = await client.get(ApiEndpoints.parameters, query: {'assetType': assetType});
          return ParameterDefModel.listFromJson(data);
        },
        mock: () => ParameterDefModel.mockList(assetType),
      );
}
