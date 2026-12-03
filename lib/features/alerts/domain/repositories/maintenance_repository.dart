import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../entities/alert_requests.dart';
import '../entities/maintenance_entry.dart';

/// Contract implemented in the data layer (E01–E03).
abstract class MaintenanceRepository {
  Future<Either<Failure, List<MaintenanceEntry>>> getActive(SearchFilterRequest request);
  Future<Either<Failure, MaintenanceEntry>> activate(MaintenanceRequest request);
  Future<Either<Failure, void>> clear(String id);
}
