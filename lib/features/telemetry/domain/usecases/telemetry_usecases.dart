import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/parameter_def.dart';
import '../entities/telemetry_history.dart';
import '../entities/telemetry_live.dart';
import '../repositories/telemetry_repository.dart';

/// G01 — latest parameter values and status per asset (exactly one asset type).
class GetTelemetryLive implements UseCase<TelemetryLive, SearchFilterRequest> {
  final TelemetryRepository repository;
  GetTelemetryLive(this.repository);

  @override
  Future<Either<Failure, TelemetryLive>> call(SearchFilterRequest params) =>
      repository.getLive(params);
}

/// G02 — time-stamped readings in a period, oldest first.
class GetTelemetryHistory implements UseCase<TelemetryHistory, SearchFilterRequest> {
  final TelemetryRepository repository;
  GetTelemetryHistory(this.repository);

  @override
  Future<Either<Failure, TelemetryHistory>> call(SearchFilterRequest params) =>
      repository.getHistory(params);
}

/// G03 — parameters and limits of one asset type (params = asset type code).
class GetParameters implements UseCase<List<ParameterDef>, String> {
  final TelemetryRepository repository;
  GetParameters(this.repository);

  @override
  Future<Either<Failure, List<ParameterDef>>> call(String params) =>
      repository.getParameters(params);
}
