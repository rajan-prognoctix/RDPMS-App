import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/admin_user.dart';
import '../entities/audit_event.dart';
import '../entities/config_setting.dart';

/// Contract implemented in the data layer.
abstract class AdminRepository {
  // ---------- Users (§11.6, L01, L03) ----------
  Future<Either<Failure, List<AdminUser>>> getUsers();

  /// Fails if the user ID or mobile is already used (§11.8).
  Future<Either<Failure, AdminUser>> createUser(AdminUser user);

  /// Saves an existing user (matched by user ID): edit, unlock, disable, enable.
  Future<Either<Failure, AdminUser>> updateUser(AdminUser user);

  /// Unlinks the user's phone (user changed phone).
  Future<Either<Failure, AdminUser>> resetDevice(AdminUser user);

  /// Approves a pending device.
  Future<Either<Failure, AdminUser>> approveDevice(AdminUser user);

  // ---------- Configurable parameters (Annex D §17, L04) ----------
  Future<Either<Failure, List<ConfigSetting>>> getConfigSettings();

  /// Saves the values of [setting]; returns the full list after saving.
  /// The server writes the change to the audit log.
  Future<Either<Failure, List<ConfigSetting>>> updateConfigSetting(ConfigSetting setting);

  // ---------- Audit log (Annex D §19, L05) ----------
  /// Newest first.
  Future<Either<Failure, List<AuditEvent>>> getAuditLog({
    required DateTime from,
    required DateTime to,
  });
}
