import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/alert_requests.dart';
import '../entities/maintenance_entry.dart';
import '../repositories/maintenance_repository.dart';

/// E01 — assets now in maintenance mode.
class GetActiveMaintenance implements UseCase<List<MaintenanceEntry>, SearchFilterRequest> {
  final MaintenanceRepository repository;
  GetActiveMaintenance(this.repository);

  @override
  Future<Either<Failure, List<MaintenanceEntry>>> call(SearchFilterRequest params) =>
      repository.getActive(params);
}

/// E02 — activate maintenance mode, or change the period of the same asset.
class ActivateMaintenance implements UseCase<MaintenanceEntry, MaintenanceRequest> {
  final MaintenanceRepository repository;
  ActivateMaintenance(this.repository);

  @override
  Future<Either<Failure, MaintenanceEntry>> call(MaintenanceRequest params) =>
      repository.activate(params);
}

/// E03 — clear maintenance mode early; params = entry id.
class ClearMaintenance implements UseCase<void, String> {
  final MaintenanceRepository repository;
  ClearMaintenance(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) => repository.clear(params);
}
