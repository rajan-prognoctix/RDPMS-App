import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../entities/parameter_def.dart';
import '../entities/telemetry_history.dart';
import '../entities/telemetry_live.dart';

/// Contract implemented in the data layer.
abstract class TelemetryRepository {
  Future<Either<Failure, TelemetryLive>> getLive(SearchFilterRequest request);
  Future<Either<Failure, TelemetryHistory>> getHistory(SearchFilterRequest request);
  Future<Either<Failure, List<ParameterDef>>> getParameters(String assetType);
}
