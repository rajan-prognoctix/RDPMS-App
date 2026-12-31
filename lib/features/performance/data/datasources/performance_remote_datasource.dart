import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/mock_api.dart';
import '../../../../core/network/search_filter_request.dart';
import '../models/actual_failures_model.dart';
import '../models/actual_failures_request_model.dart';
import '../models/performance_model.dart';

abstract class PerformanceRemoteDataSource {
  Future<List<PerformanceModel>> getPerformance(SearchFilterRequest request);

  /// [date] is "YYYY-MM-DD".
  Future<ActualFailuresModel> getActualFailures({required String station, required String date});

  Future<void> saveActualFailures(ActualFailuresRequestModel request);
}

class PerformanceRemoteDataSourceImpl implements PerformanceRemoteDataSource {
  final ApiClient client;
  PerformanceRemoteDataSourceImpl(this.client);

  @override
  Future<List<PerformanceModel>> getPerformance(SearchFilterRequest request) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.performance, data: {
            // K01 answers 400 without `alert_source`.
            'alert_source': const ['ALL'],
            ...request.toJson(),
          });
          return PerformanceModel.listFromJson(data);
        },
        mock: PerformanceModel.mock,
      );

  @override
  Future<ActualFailuresModel> getActualFailures({required String station, required String date}) =>
      callApi(
        api: () async {
          final data = await client.get(
            ApiEndpoints.actualFailures,
            query: {'station': station, 'date': date},
          );
          return ActualFailuresModel.fromJson(data);
        },
        mock: () => ActualFailuresModel.mock(station: station, date: date),
      );

  @override
  Future<void> saveActualFailures(ActualFailuresRequestModel request) => callApi<void>(
        api: () => client.post(ApiEndpoints.actualFailures, data: request.toJson()),
        mock: () {},
      );
}
