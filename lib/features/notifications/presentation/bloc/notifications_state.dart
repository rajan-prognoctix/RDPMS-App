part of 'notifications_bloc.dart';

final class NotificationsState extends Equatable {
  /// Progress of the F03 load.
  final BlocStatus status;

  /// F03 list, newest first.
  final List<AppNotification> notifications;

  final String? error;

  /// Progress of the last Ack (D03), of alert [ackAlertId].
  final BlocStatus ackStatus;
  final String? ackAlertId;
  final String? ackError;

  const NotificationsState({
    this.status = BlocStatus.initial,
    this.notifications = const [],
    this.error,
    this.ackStatus = BlocStatus.initial,
    this.ackAlertId,
    this.ackError,
  });

  /// True until the first load finishes.
  bool get loading => status.isInitial || status.isLoading;

  /// Notifications this user should see: kinds meant for their role
  /// (Annex D §1, §5, §19) and stations inside their jurisdiction (Annex G note 2).
  List<AppNotification> visibleTo(UserRole role, Jurisdiction jurisdiction) => [
        for (final n in notifications)
          if (n.kind.visibleTo(role) && (n.sc == null || jurisdiction.allowsStation(n.sc!))) n,
      ];

  int unreadFor(UserRole role, Jurisdiction jurisdiction) =>
      visibleTo(role, jurisdiction).where((n) => !n.read).length;

  NotificationsState copyWith({
    BlocStatus? status,
    List<AppNotification>? notifications,
    String? Function()? error,
    BlocStatus? ackStatus,
    String? Function()? ackAlertId,
    String? Function()? ackError,
  }) =>
      NotificationsState(
        status: status ?? this.status,
        notifications: notifications ?? this.notifications,
        error: error != null ? error() : this.error,
        ackStatus: ackStatus ?? this.ackStatus,
        ackAlertId: ackAlertId != null ? ackAlertId() : this.ackAlertId,
        ackError: ackError != null ? ackError() : this.ackError,
      );

  @override
  List<Object?> get props => [status, notifications, error, ackStatus, ackAlertId, ackError];
}
