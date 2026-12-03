import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../entities/health_live.dart';
import '../entities/station_health.dart';
import '../entities/health_summary_row.dart';

/// Contract implemented in the data layer.
abstract class HealthRepository {
  Future<Either<Failure, HealthLive>> getLive(SearchFilterRequest request);
  Future<Either<Failure, List<StationHealth>>> getPictorial(SearchFilterRequest request);
  Future<Either<Failure, List<HealthSummaryRow>>> getSummary(SearchFilterRequest request);
}
