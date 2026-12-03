import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/actual_failures.dart';
import '../../domain/entities/actual_failures_request.dart';
import '../../domain/entities/performance.dart';
import '../../domain/repositories/performance_repository.dart';
import '../datasources/performance_remote_datasource.dart';
import '../models/actual_failures_request_model.dart';

class PerformanceRepositoryImpl implements PerformanceRepository {
  final PerformanceRemoteDataSource remote;
  PerformanceRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, List<Performance>>> getPerformance(SearchFilterRequest request) =>
      apiCall(() => remote.getPerformance(request));

  @override
  Future<Either<Failure, ActualFailures>> getActualFailures({
    required String station,
    required String date,
  }) =>
      apiCall(() => remote.getActualFailures(station: station, date: date));

  @override
  Future<Either<Failure, Unit>> saveActualFailures(ActualFailuresRequest request) =>
      apiCall(() async {
        await remote.saveActualFailures(ActualFailuresRequestModel.fromEntity(request));
        return unit;
      });
}
