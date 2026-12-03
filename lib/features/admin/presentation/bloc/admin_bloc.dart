import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/entities/audit_event.dart';
import '../../domain/entities/config_setting.dart';
import '../../domain/usecases/admin_usecases.dart';

part 'admin_event.dart';
part 'admin_state.dart';

/// Admin page: users (create, edit, disable / enable, unlock, device
/// reset / approve — L01, L03), configurable parameters (Annex D §17, L04)
/// and the audit log (§19, L05).
///
/// Every command reports its progress in [AdminState.actionStatus] (with
/// [AdminState.action] telling which one). The reply of each command replaces
/// that item in the state, so no extra reload is needed.
class AdminBloc extends Bloc<AdminEvent, AdminState> {
  final GetUsers getUsers;
  final CreateUser createUser;
  final UpdateUser updateUser;
  final ResetDevice resetDevice;
  final ApproveDevice approveDevice;
  final GetConfigSettings getConfigSettings;
  final UpdateConfigSetting updateConfigSetting;
  final GetAuditLog getAuditLog;

  AdminBloc({
    required this.getUsers,
    required this.createUser,
    required this.updateUser,
    required this.resetDevice,
    required this.approveDevice,
    required this.getConfigSettings,
    required this.updateConfigSetting,
    required this.getAuditLog,
  }) : super(AdminState(auditPeriod: AuditLogPeriod.lastDays(30))) {
    on<AdminRequested>(_onRequested);
    on<AdminAuditRequested>(_onAuditRequested);
    on<AdminUserCreated>(_onUserCreated);
    on<AdminUserUpdated>(_onUserUpdated);
    on<AdminDeviceApproved>(_onDeviceApproved);
    on<AdminDeviceResetRequested>(_onDeviceReset);
    on<AdminUserDisabledChanged>(_onDisabledChanged);
    on<AdminUserUnlocked>(_onUnlocked);
    on<AdminConfigSaved>(_onConfigSaved);
  }

  /// L01 users, L04 settings and L05 audit log for the current period.
  Future<void> _onRequested(AdminRequested event, Emitter<AdminState> emit) async {
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));
    final users = await getUsers(const NoParams());
    final settings = await getConfigSettings(const NoParams());
    final audit = await getAuditLog(state.auditPeriod);
    String? error;
    T valueOr<T>(Either<Failure, T> r, T fallback) => r.match((f) {
          error ??= f.message;
          return fallback;
        }, (v) => v);
    final usersValue = valueOr(users, const <AdminUser>[]);
    final settingsValue = valueOr(settings, const <ConfigSetting>[]);
    final auditValue = valueOr(audit, const <AuditEvent>[]);
    emit(state.copyWith(
      status: error == null ? BlocStatus.success : BlocStatus.failure,
      users: usersValue,
      settings: settingsValue,
      auditLog: auditValue,
      error: () => error,
    ));
  }

  /// Reloads the audit log for a new period (L05); the period changes only
  /// when the load succeeds.
  Future<void> _onAuditRequested(AdminAuditRequested event, Emitter<AdminState> emit) async {
    emit(state.startAction(AdminAction.loadAudit));
    final result = await getAuditLog(event.period);
    emit(result.match(
      (f) => state.actionFailed(f.message),
      (events) => state.copyWith(
        auditPeriod: event.period,
        auditLog: events,
        actionStatus: BlocStatus.success,
      ),
    ));
  }

  Future<void> _onUserCreated(AdminUserCreated event, Emitter<AdminState> emit) =>
      _saveUser(emit, AdminAction.create, event.user, createUser(event.user));

  Future<void> _onUserUpdated(AdminUserUpdated event, Emitter<AdminState> emit) =>
      _saveUser(emit, AdminAction.update, event.user, updateUser(event.user));

  Future<void> _onDeviceApproved(AdminDeviceApproved event, Emitter<AdminState> emit) =>
      _withUser(emit, AdminAction.approveDevice, event.userId, approveDevice.call);

  Future<void> _onDeviceReset(AdminDeviceResetRequested event, Emitter<AdminState> emit) =>
      _withUser(emit, AdminAction.resetDevice, event.userId, resetDevice.call);

  Future<void> _onDisabledChanged(AdminUserDisabledChanged event, Emitter<AdminState> emit) =>
      _withUser(
        emit,
        event.disabled ? AdminAction.disable : AdminAction.enable,
        event.userId,
        (user) => updateUser(user.copyWith(
          status: event.disabled ? UserStatus.disabled : user.enabledStatus,
        )),
      );

  /// Locked → Active.
  Future<void> _onUnlocked(AdminUserUnlocked event, Emitter<AdminState> emit) => _withUser(
        emit,
        AdminAction.unlock,
        event.userId,
        (user) => updateUser(user.copyWith(status: UserStatus.active)),
      );

  /// Saves a §17 parameter; the server logs the change (Annex D §19).
  Future<void> _onConfigSaved(AdminConfigSaved event, Emitter<AdminState> emit) async {
    emit(state.startAction(AdminAction.saveConfig, setting: event.setting));
    final result = await updateConfigSetting(event.setting);
    emit(result.match(
      (f) => state.actionFailed(f.message),
      (settings) => state.copyWith(settings: settings, actionStatus: BlocStatus.success),
    ));
  }

  AdminUser? _find(String userId) => state.users.where((u) => u.userId == userId).firstOrNull;

  /// Runs [action] on the listed user with [userId].
  Future<void> _withUser(
    Emitter<AdminState> emit,
    AdminAction action,
    String userId,
    Future<Either<Failure, AdminUser>> Function(AdminUser) send,
  ) async {
    final user = _find(userId);
    if (user == null) {
      emit(state.startAction(action));
      emit(state.actionFailed('User not found'));
      return;
    }
    await _saveUser(emit, action, user, send(user));
  }

  /// Emits loading, then puts the saved user in the list (replaces the one
  /// with the same ID, or adds it on top) or emits the error.
  Future<void> _saveUser(
    Emitter<AdminState> emit,
    AdminAction action,
    AdminUser user,
    Future<Either<Failure, AdminUser>> request,
  ) async {
    emit(state.startAction(action, user: user));
    final result = await request;
    emit(result.match((f) => state.actionFailed(f.message), (saved) {
      final exists = state.users.any((u) => u.userId == saved.userId);
      return state.copyWith(
        users: exists
            ? [for (final u in state.users) u.userId == saved.userId ? saved : u]
            : [saved, ...state.users],
        actionStatus: BlocStatus.success,
      );
    }));
  }
}
