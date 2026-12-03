import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/alert_requests.dart';
import '../../domain/entities/maintenance_entry.dart';
import '../../domain/repositories/maintenance_repository.dart';
import '../datasources/maintenance_remote_datasource.dart';
import '../models/alert_request_models.dart';

class MaintenanceRepositoryImpl implements MaintenanceRepository {
  final MaintenanceRemoteDataSource remote;
  MaintenanceRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, List<MaintenanceEntry>>> getActive(SearchFilterRequest request) =>
      apiCall(() => remote.getActive(request));

  @override
  Future<Either<Failure, MaintenanceEntry>> activate(MaintenanceRequest request) =>
      apiCall(() => remote.activate(MaintenanceRequestModel.fromEntity(request)));

  @override
  Future<Either<Failure, void>> clear(String id) => apiCall(() => remote.clear(id));
}
