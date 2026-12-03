import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/admin_user.dart';
import '../entities/audit_event.dart';
import '../entities/config_setting.dart';
import '../repositories/admin_repository.dart';

/// L01 — users of the admin's jurisdiction.
class GetUsers implements UseCase<List<AdminUser>, NoParams> {
  final AdminRepository repository;
  GetUsers(this.repository);

  @override
  Future<Either<Failure, List<AdminUser>>> call(NoParams params) => repository.getUsers();
}

/// L01 — add a user.
class CreateUser implements UseCase<AdminUser, AdminUser> {
  final AdminRepository repository;
  CreateUser(this.repository);

  @override
  Future<Either<Failure, AdminUser>> call(AdminUser user) => repository.createUser(user);
}

/// L01 — edit, unlock, disable or enable a user.
class UpdateUser implements UseCase<AdminUser, AdminUser> {
  final AdminRepository repository;
  UpdateUser(this.repository);

  @override
  Future<Either<Failure, AdminUser>> call(AdminUser user) => repository.updateUser(user);
}

/// L03 — reset the user's phone.
class ResetDevice implements UseCase<AdminUser, AdminUser> {
  final AdminRepository repository;
  ResetDevice(this.repository);

  @override
  Future<Either<Failure, AdminUser>> call(AdminUser user) => repository.resetDevice(user);
}

/// L03 — approve a pending device.
class ApproveDevice implements UseCase<AdminUser, AdminUser> {
  final AdminRepository repository;
  ApproveDevice(this.repository);

  @override
  Future<Either<Failure, AdminUser>> call(AdminUser user) => repository.approveDevice(user);
}

/// L04 — configurable parameters.
class GetConfigSettings implements UseCase<List<ConfigSetting>, NoParams> {
  final AdminRepository repository;
  GetConfigSettings(this.repository);

  @override
  Future<Either<Failure, List<ConfigSetting>>> call(NoParams params) =>
      repository.getConfigSettings();
}

/// L04 — save one §17 row; returns the full list.
class UpdateConfigSetting implements UseCase<List<ConfigSetting>, ConfigSetting> {
  final AdminRepository repository;
  UpdateConfigSetting(this.repository);

  @override
  Future<Either<Failure, List<ConfigSetting>>> call(ConfigSetting setting) =>
      repository.updateConfigSetting(setting);
}

/// L05 — audit log for a period.
class GetAuditLog implements UseCase<List<AuditEvent>, AuditLogPeriod> {
  final AdminRepository repository;
  GetAuditLog(this.repository);

  @override
  Future<Either<Failure, List<AuditEvent>>> call(AuditLogPeriod params) =>
      repository.getAuditLog(from: params.from, to: params.to);
}

class AuditLogPeriod extends Equatable {
  final DateTime from;
  final DateTime to;
  const AuditLogPeriod({required this.from, required this.to});

  /// Last [days] days up to now.
  factory AuditLogPeriod.lastDays(int days) {
    final now = DateTime.now();
    return AuditLogPeriod(from: now.subtract(Duration(days: days)), to: now);
  }

  @override
  List<Object?> get props => [from, to];
}
