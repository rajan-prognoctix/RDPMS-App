import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/mock_api.dart';
import '../../../../core/network/search_filter_request.dart';
import '../models/health_live_model.dart';
import '../models/health_pictorial_model.dart';
import '../models/health_summary_model.dart';

abstract class HealthRemoteDataSource {
  Future<HealthLiveModel> getLive(SearchFilterRequest request);
  Future<List<StationHealthModel>> getPictorial(SearchFilterRequest request);
  Future<List<HealthSummaryRowModel>> getSummary(SearchFilterRequest request);
}

class HealthRemoteDataSourceImpl implements HealthRemoteDataSource {
  final ApiClient client;
  HealthRemoteDataSourceImpl(this.client);

  @override
  Future<HealthLiveModel> getLive(SearchFilterRequest request) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.healthLive, data: request.toJson());
          return HealthLiveModel.fromJson(data);
        },
        mock: () => HealthLiveModel.mock(request),
      );

  @override
  Future<List<StationHealthModel>> getPictorial(SearchFilterRequest request) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.healthPictorial, data: request.toJson());
          return StationHealthModel.listFromJson(data);
        },
        mock: () => StationHealthModel.mockList(request),
      );

  @override
  Future<List<HealthSummaryRowModel>> getSummary(SearchFilterRequest request) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.healthSummary, data: request.toJson());
          return HealthSummaryRowModel.listFromJson(data);
        },
        mock: () => HealthSummaryRowModel.mockList(request),
      );
}
