part of 'admin_bloc.dart';

/// The command reported in [AdminState.actionStatus].
enum AdminAction {
  create,
  update,
  approveDevice,
  resetDevice,
  disable,
  enable,
  unlock,
  saveConfig,
  loadAudit;

  /// Create / Edit user page commands.
  bool get isUserForm => this == create || this == update;
}

final class AdminState extends Equatable {
  /// Initial load of users, settings and audit log.
  final BlocStatus status;
  final List<AdminUser> users;
  final List<ConfigSetting> settings;
  final List<AuditEvent> auditLog;
  final AuditLogPeriod auditPeriod;
  final String? error;

  /// Last command and its progress.
  final AdminAction? action;
  final BlocStatus actionStatus;
  final String? actionError;

  /// The user the last command was for (as before the command).
  final AdminUser? actionUser;

  /// The §17 parameter the last [AdminAction.saveConfig] was for.
  final ConfigSetting? actionSetting;

  const AdminState({
    this.status = BlocStatus.initial,
    this.users = const [],
    this.settings = const [],
    this.auditLog = const [],
    required this.auditPeriod,
    this.error,
    this.action,
    this.actionStatus = BlocStatus.initial,
    this.actionError,
    this.actionUser,
    this.actionSetting,
  });

  /// True until the first load finishes.
  bool get loading => status.isInitial || status.isLoading;

  /// True while a Create / Edit user command is running.
  bool get savingUser => actionStatus.isLoading && (action?.isUserForm ?? false);

  /// Starts [action]: loading, no error.
  AdminState startAction(AdminAction action, {AdminUser? user, ConfigSetting? setting}) =>
      AdminState(
        status: status,
        users: users,
        settings: settings,
        auditLog: auditLog,
        auditPeriod: auditPeriod,
        error: error,
        action: action,
        actionStatus: BlocStatus.loading,
        actionUser: user,
        actionSetting: setting,
      );

  /// The running command failed with [message].
  AdminState actionFailed(String message) => copyWith(
        actionStatus: BlocStatus.failure,
        actionError: () => message,
      );

  AdminState copyWith({
    BlocStatus? status,
    List<AdminUser>? users,
    List<ConfigSetting>? settings,
    List<AuditEvent>? auditLog,
    AuditLogPeriod? auditPeriod,
    String? Function()? error,
    BlocStatus? actionStatus,
    String? Function()? actionError,
  }) =>
      AdminState(
        status: status ?? this.status,
        users: users ?? this.users,
        settings: settings ?? this.settings,
        auditLog: auditLog ?? this.auditLog,
        auditPeriod: auditPeriod ?? this.auditPeriod,
        error: error != null ? error() : this.error,
        action: action,
        actionStatus: actionStatus ?? this.actionStatus,
        actionError: actionError != null ? actionError() : this.actionError,
        actionUser: actionUser,
        actionSetting: actionSetting,
      );

  @override
  List<Object?> get props => [
        status,
        users,
        settings,
        auditLog,
        auditPeriod,
        error,
        action,
        actionStatus,
        actionError,
        actionUser,
        actionSetting,
      ];
}
