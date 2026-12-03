import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/actual_failures.dart';
import '../entities/actual_failures_request.dart';
import '../entities/performance.dart';
import '../repositories/performance_repository.dart';

/// K01 — the three performance measures per station.
class GetPerformance implements UseCase<List<Performance>, SearchFilterRequest> {
  final PerformanceRepository repository;
  GetPerformance(this.repository);

  @override
  Future<Either<Failure, List<Performance>>> call(SearchFilterRequest params) =>
      repository.getPerformance(params);
}

/// K02 — a station's assets for one date with any saved entry.
class GetActualFailures implements UseCase<ActualFailures, ActualFailuresQuery> {
  final PerformanceRepository repository;
  GetActualFailures(this.repository);

  @override
  Future<Either<Failure, ActualFailures>> call(ActualFailuresQuery params) =>
      repository.getActualFailures(station: params.station, date: params.date);
}

/// K03 — save the actual failures entered for a station and date.
class SaveActualFailures implements UseCase<Unit, ActualFailuresRequest> {
  final PerformanceRepository repository;
  SaveActualFailures(this.repository);

  @override
  Future<Either<Failure, Unit>> call(ActualFailuresRequest params) =>
      repository.saveActualFailures(params);
}

/// Station code + date ("YYYY-MM-DD") for [GetActualFailures].
class ActualFailuresQuery {
  final String station;
  final String date;
  const ActualFailuresQuery({required this.station, required this.date});
}
