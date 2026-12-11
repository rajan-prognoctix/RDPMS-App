import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/mock_api.dart';
import '../../../../core/network/search_filter_request.dart';
import '../models/dashboard_summary_model.dart';
import '../models/server_utilisation_model.dart';

abstract class DashboardRemoteDataSource {
  Future<DashboardSummaryModel> getSummary(SearchFilterRequest request);
  Future<ServerUtilisationModel> getServerUtilisation();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final ApiClient client;
  DashboardRemoteDataSourceImpl(this.client);

  @override
  Future<DashboardSummaryModel> getSummary(SearchFilterRequest request) => callApi(
        api: () async {
          // Swagger C01: only zone, division and station (all required).
          final data = await client.post(
            ApiEndpoints.dashboardSummary,
            data: request.toPlacesJson(),
          );
          return DashboardSummaryModel.fromJson(data);
        },
        mock: DashboardSummaryModel.mock,
      );

  @override
  Future<ServerUtilisationModel> getServerUtilisation() => callApi(
        api: () async {
          final data = await client.get(ApiEndpoints.systemUtilisation);
          return ServerUtilisationModel.fromJson(data);
        },
        mock: ServerUtilisationModel.mock,
      );
}
