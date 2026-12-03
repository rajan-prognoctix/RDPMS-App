part of 'notifications_bloc.dart';

final class NotificationsState extends Equatable {
  /// Progress of the F03 load.
  final BlocStatus status;

  /// F03 list, newest first.
  final List<AppNotification> notifications;

  /// New alerts received from F02 polls this session, newest first.
  final List<AppNotification> newAlerts;

  /// `since` of the next F02 poll (the last server time received).
  final DateTime? since;

  /// True while F02 is polled (user signed in).
  final bool polling;
  final String? error;

  const NotificationsState({
    this.status = BlocStatus.initial,
    this.notifications = const [],
    this.newAlerts = const [],
    this.since,
    this.polling = false,
    this.error,
  });

  /// True until the first load finishes.
  bool get loading => status.isInitial || status.isLoading;

  /// F03 list plus the F02 new alerts it does not have yet, newest first.
  /// The same alert is never listed twice (API document F02).
  List<AppNotification> get items {
    final extra = [
      for (final n in newAlerts)
        if (!notifications.any((m) => _sameNewAlert(m, n))) n,
    ];
    if (extra.isEmpty) return notifications;
    return [...notifications, ...extra]..sort((a, b) => b.time.compareTo(a.time));
  }

  /// True when [listed] (F03) is the notification [polled] (F02) was made
  /// for: same id, or the first "new alert" push of the same alert.
  static bool _sameNewAlert(AppNotification listed, AppNotification polled) =>
      listed.id == polled.id ||
      (listed.alertId != null &&
          listed.alertId == polled.alertId &&
          listed.kind.isSignalling &&
          !listed.isRepeat &&
          listed.escalatedTo == null);

  /// Notifications this user should see: kinds meant for their role
  /// (Annex D §1, §5, §19) and stations inside their jurisdiction (Annex G note 2).
  List<AppNotification> visibleTo(UserRole role, Jurisdiction jurisdiction) => [
        for (final n in items)
          if (n.kind.visibleTo(role) && (n.sc == null || jurisdiction.allowsStation(n.sc!))) n,
      ];

  int unreadFor(UserRole role, Jurisdiction jurisdiction) =>
      visibleTo(role, jurisdiction).where((n) => !n.read).length;

  NotificationsState copyWith({
    BlocStatus? status,
    List<AppNotification>? notifications,
    List<AppNotification>? newAlerts,
    DateTime? since,
    bool? polling,
    String? Function()? error,
  }) =>
      NotificationsState(
        status: status ?? this.status,
        notifications: notifications ?? this.notifications,
        newAlerts: newAlerts ?? this.newAlerts,
        since: since ?? this.since,
        polling: polling ?? this.polling,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [status, notifications, newAlerts, since, polling, error];
}
