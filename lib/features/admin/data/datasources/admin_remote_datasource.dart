import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/mock_api.dart';
import '../../../../core/utils/date_formats.dart';
import '../../domain/entities/admin_user.dart';
import '../models/admin_user_model.dart';
import '../models/audit_event_model.dart';
import '../models/config_param_model.dart';

/// Admin APIs (L01, L03, L04, L05). HQ and Division users only.
///
/// While the backend is not deployed the mock can't store anything: add,
/// edit and device calls echo the request back.
abstract class AdminRemoteDataSource {
  /// L01 — GET /admin/users.
  Future<List<AdminUserModel>>  getUsers();

  /// L01 — POST /admin/users. The user starts as NOT_ACTIVATED.
  Future<AdminUserModel> createUser(AdminUser user);

  /// L01 — PUT /admin/users/{userId} (edit, unlock, disable).
  Future<AdminUserModel> updateUser(AdminUser user);

  /// L03 — POST /admin/users/{userId}/device/reset.
  Future<AdminUserModel> resetDevice(AdminUser user);

  /// L03 — POST /admin/users/{userId}/device/approve.
  Future<AdminUserModel> approveDevice(AdminUser user);

  /// L04 — GET /admin/config.
  Future<List<ConfigParamModel>> getConfig();

  /// L04 — PUT /admin/config with `{ key: value }`; returns the full list.
  Future<List<ConfigParamModel>> updateConfig(Map<String, dynamic> changes);

  /// L05 — POST /admin/audit with `{ from, to }`; newest first.
  Future<List<AuditEventModel>> getAuditLog({required DateTime from, required DateTime to});
}

class AdminRemoteDataSourceImpl implements AdminRemoteDataSource {
  final ApiClient client;
  AdminRemoteDataSourceImpl(this.client);

  @override
  Future<List<AdminUserModel>> getUsers() => callApi(
        api: () async {
          final data = await client.get(ApiEndpoints.adminUsers);
          return AdminUserModel.listFromJson(data);
        },
        mock: AdminUserModel.mock,
      );

  @override
  Future<AdminUserModel> createUser(AdminUser user) {
    final body = {
      ...AdminUserModel.toJson(user),
      'status': AdminUserModel.statusCode(UserStatus.notActivated),
    };
    return callApi(
      api: () async {
        final data = await client.post(ApiEndpoints.adminUsers, data: body);
        return AdminUserModel.fromJson(data);
      },
      mock: () => AdminUserModel.fromJson(body),
    );
  }

  @override
  Future<AdminUserModel> updateUser(AdminUser user) {
    final body = AdminUserModel.toJson(user);
    return callApi(
      api: () async {
        final data = await client.put(ApiEndpoints.adminUser(user.userId), data: body);
        return AdminUserModel.fromJson(data);
      },
      mock: () => _echo(user),
    );
  }

  @override
  Future<AdminUserModel> resetDevice(AdminUser user) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.adminUserDeviceReset(user.userId));
          return AdminUserModel.fromJson(data);
        },
        // The phone is unlinked; the next sign-in on a new phone needs approval.
        mock: () => _echo(user.copyWith(deviceLinked: false, clearMobileDevice: true)),
      );

  @override
  Future<AdminUserModel> approveDevice(AdminUser user) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.adminUserDeviceApprove(user.userId));
          return AdminUserModel.fromJson(data);
        },
        mock: () => _echo(user.copyWith(
          status: UserStatus.active,
          deviceLinked: true,
          mobileDevice: user.mobileDevice ?? 'Mobile · approved',
        )),
      );

  @override
  Future<List<ConfigParamModel>> getConfig() => callApi(
        api: () async {
          final data = await client.get(ApiEndpoints.adminConfig);
          return ConfigParamModel.listFromJson(data);
        },
        mock: ConfigParamModel.mock,
      );

  @override
  Future<List<ConfigParamModel>> updateConfig(Map<String, dynamic> changes) => callApi(
        api: () async {
          final data = await client.put(ApiEndpoints.adminConfig, data: changes);
          return ConfigParamModel.listFromJson(data);
        },
        mock: () => ConfigParamModel.mock(changes),
      );

  @override
  Future<List<AuditEventModel>> getAuditLog({required DateTime from, required DateTime to}) =>
      callApi(
        api: () async {
          final data = await client.post(
            ApiEndpoints.adminAudit,
            data: AuditEventModel.requestJson(from: from, to: to),
          );
          return AuditEventModel.listFromJson(data);
        },
        mock: AuditEventModel.mock,
      );

  /// Mock reply: [user] sent through the same JSON the server would return.
  AdminUserModel _echo(AdminUser user) => AdminUserModel.fromJson({
        ...AdminUserModel.toJson(user),
        'mobile': user.mobile,
        'desktopRegistered': user.desktopRegistered,
        'mobileDevice': user.mobileDevice,
        'lastSignIn': user.lastSignIn == null ? null : DateFormats.api(user.lastSignIn!),
      });
}
