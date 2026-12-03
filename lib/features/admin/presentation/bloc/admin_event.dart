part of 'admin_bloc.dart';

sealed class AdminEvent extends Equatable {
  const AdminEvent();

  @override
  List<Object?> get props => [];
}

/// Page opened: load users (L01), configuration (L04) and audit log (L05).
final class AdminRequested extends AdminEvent {
  const AdminRequested();
}

/// Audit log period changed: load L05 for [period].
final class AdminAuditRequested extends AdminEvent {
  final AuditLogPeriod period;
  const AdminAuditRequested(this.period);

  @override
  List<Object?> get props => [period];
}

/// Create user submitted (L01 POST /admin/users).
final class AdminUserCreated extends AdminEvent {
  final AdminUser user;
  const AdminUserCreated(this.user);

  @override
  List<Object?> get props => [user];
}

/// Edit user submitted (L01 PUT /admin/users/{id}).
final class AdminUserUpdated extends AdminEvent {
  final AdminUser user;
  const AdminUserUpdated(this.user);

  @override
  List<Object?> get props => [user];
}

/// Approve the user's pending device (L03).
final class AdminDeviceApproved extends AdminEvent {
  final String userId;
  const AdminDeviceApproved(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Reset (unlink) the user's phone (L03).
final class AdminDeviceResetRequested extends AdminEvent {
  final String userId;
  const AdminDeviceResetRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Disable or enable a user (L01 PUT).
final class AdminUserDisabledChanged extends AdminEvent {
  final String userId;
  final bool disabled;
  const AdminUserDisabledChanged(this.userId, {required this.disabled});

  @override
  List<Object?> get props => [userId, disabled];
}

/// Unlock a locked user: Locked → Active (L01 PUT).
final class AdminUserUnlocked extends AdminEvent {
  final String userId;
  const AdminUserUnlocked(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Save one Annex D §17 parameter (L04 PUT /admin/config).
final class AdminConfigSaved extends AdminEvent {
  final ConfigSetting setting;
  const AdminConfigSaved(this.setting);

  @override
  List<Object?> get props => [setting];
}
