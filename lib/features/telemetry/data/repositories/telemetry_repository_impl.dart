import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/repositories/telemetry_repository.dart';
import '../datasources/telemetry_remote_datasource.dart';
import '../../domain/entities/parameter_def.dart';
import '../../domain/entities/telemetry_history.dart';
import '../../domain/entities/telemetry_live.dart';

class TelemetryRepositoryImpl implements TelemetryRepository {
  final TelemetryRemoteDataSource remote;
  TelemetryRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, TelemetryLive>> getLive(SearchFilterRequest request) =>
      apiCall(() => remote.getLive(request));

  @override
  Future<Either<Failure, TelemetryHistory>> getHistory(SearchFilterRequest request) =>
      apiCall(() => remote.getHistory(request));

  @override
  Future<Either<Failure, List<ParameterDef>>> getParameters(String assetType) =>
      apiCall(() => remote.getParameters(assetType));
}
