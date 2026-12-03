import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../entities/dashboard_summary.dart';
import '../entities/server_utilisation.dart';

/// Contract implemented in the data layer.
abstract class DashboardRepository {
  Future<Either<Failure, DashboardSummary>> getSummary(SearchFilterRequest request);
  Future<Either<Failure, ServerUtilisation>> getServerUtilisation();
}
