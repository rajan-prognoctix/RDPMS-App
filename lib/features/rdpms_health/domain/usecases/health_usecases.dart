import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/health_live.dart';
import '../entities/station_health.dart';
import '../entities/health_summary_row.dart';
import '../repositories/health_repository.dart';

/// H01 — totals and faulty sensors, IoTs, network and station gateways.
class GetHealthLive implements UseCase<HealthLive, SearchFilterRequest> {
  final HealthRepository repository;
  GetHealthLive(this.repository);

  @override
  Future<Either<Failure, HealthLive>> call(SearchFilterRequest params) =>
      repository.getLive(params);
}

/// H02 — stations with gateway, network, IoTs and sensor status.
class GetHealthPictorial implements UseCase<List<StationHealth>, SearchFilterRequest> {
  final HealthRepository repository;
  GetHealthPictorial(this.repository);

  @override
  Future<Either<Failure, List<StationHealth>>> call(SearchFilterRequest params) =>
      repository.getPictorial(params);
}

/// H03 — % availability in a period.
class GetHealthSummary implements UseCase<List<HealthSummaryRow>, SearchFilterRequest> {
  final HealthRepository repository;
  GetHealthSummary(this.repository);

  @override
  Future<Either<Failure, List<HealthSummaryRow>>> call(SearchFilterRequest params) =>
      repository.getSummary(params);
}
