import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/entities/server_utilisation.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource remote;
  DashboardRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, DashboardSummary>> getSummary(SearchFilterRequest request) =>
      apiCall(() => remote.getSummary(request));

  @override
  Future<Either<Failure, ServerUtilisation>> getServerUtilisation() =>
      apiCall(() => remote.getServerUtilisation());
}
