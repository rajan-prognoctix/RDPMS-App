import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/dashboard_summary.dart';
import '../entities/server_utilisation.dart';
import '../repositories/dashboard_repository.dart';

/// C01 — asset status per asset type, sensors and IoTs.
class GetDashboardSummary implements UseCase<DashboardSummary, SearchFilterRequest> {
  final DashboardRepository repository;
  GetDashboardSummary(this.repository);

  @override
  Future<Either<Failure, DashboardSummary>> call(SearchFilterRequest params) =>
      repository.getSummary(params);
}

/// C02 — server CPU / RAM / storage use.
class GetServerUtilisation implements UseCase<ServerUtilisation, NoParams> {
  final DashboardRepository repository;
  GetServerUtilisation(this.repository);

  @override
  Future<Either<Failure, ServerUtilisation>> call(NoParams params) =>
      repository.getServerUtilisation();
}
