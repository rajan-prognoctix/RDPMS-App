import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/repositories/health_repository.dart';
import '../datasources/health_remote_datasource.dart';
import '../../domain/entities/health_live.dart';
import '../../domain/entities/station_health.dart';
import '../../domain/entities/health_summary_row.dart';

class HealthRepositoryImpl implements HealthRepository {
  final HealthRemoteDataSource remote;
  HealthRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, HealthLive>> getLive(SearchFilterRequest request) =>
      apiCall(() => remote.getLive(request));

  @override
  Future<Either<Failure, List<StationHealth>>> getPictorial(SearchFilterRequest request) =>
      apiCall(() => remote.getPictorial(request));

  @override
  Future<Either<Failure, List<HealthSummaryRow>>> getSummary(SearchFilterRequest request) =>
      apiCall(() => remote.getSummary(request));
}
