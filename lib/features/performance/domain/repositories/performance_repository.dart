import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../entities/actual_failures.dart';
import '../entities/actual_failures_request.dart';
import '../entities/performance.dart';

/// Contract implemented in the data layer.
abstract class PerformanceRepository {
  Future<Either<Failure, List<Performance>>> getPerformance(SearchFilterRequest request);

  /// [date] is "YYYY-MM-DD".
  Future<Either<Failure, ActualFailures>> getActualFailures({
    required String station,
    required String date,
  });

  Future<Either<Failure, Unit>> saveActualFailures(ActualFailuresRequest request);
}
