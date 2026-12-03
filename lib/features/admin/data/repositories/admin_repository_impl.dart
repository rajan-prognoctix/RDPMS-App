import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_call.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/entities/audit_event.dart';
import '../../domain/entities/config_setting.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/admin_remote_datasource.dart';
import '../models/config_param_model.dart';

class AdminRepositoryImpl implements AdminRepository {
  final AdminRemoteDataSource remote;
  AdminRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, List<AdminUser>>> getUsers() => apiCall(() => remote.getUsers());

  @override
  Future<Either<Failure, AdminUser>> createUser(AdminUser user) =>
      apiCall(() => remote.createUser(user));

  @override
  Future<Either<Failure, AdminUser>> updateUser(AdminUser user) =>
      apiCall(() => remote.updateUser(user));

  @override
  Future<Either<Failure, AdminUser>> resetDevice(AdminUser user) =>
      apiCall(() => remote.resetDevice(user));

  @override
  Future<Either<Failure, AdminUser>> approveDevice(AdminUser user) =>
      apiCall(() => remote.approveDevice(user));

  @override
  Future<Either<Failure, List<ConfigSetting>>> getConfigSettings() =>
      apiCall(() async => ConfigParamModel.toSettings(await remote.getConfig()));

  @override
  Future<Either<Failure, List<ConfigSetting>>> updateConfigSetting(ConfigSetting setting) =>
      apiCall(() async {
        final params = await remote.updateConfig(ConfigParamModel.changesOf(setting));
        return ConfigParamModel.toSettings(params);
      });

  @override
  Future<Either<Failure, List<AuditEvent>>> getAuditLog({
    required DateTime from,
    required DateTime to,
  }) =>
      apiCall(() => remote.getAuditLog(from: from, to: to));
}
