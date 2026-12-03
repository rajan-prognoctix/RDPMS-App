import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/auth/user_role.dart';
import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/usecases/notification_usecases.dart';
import '../../../../core/constants/app_constants.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

/// App-wide notifications, so the app-bar bell shows the unread count on
/// every tab and the Notifications page shares the same list.
///
/// F03 gives the list; while the user is signed in, F02 is polled every
/// [pollInterval] and the new alerts are merged in (each alert once).
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final GetNotifications getNotifications;
  final GetNewAlerts getNewAlerts;
  final MarkNotificationRead markNotificationRead;
  final MarkAllNotificationsRead markAllNotificationsRead;

  /// Time between two F02 polls.
  final Duration pollInterval;

  Timer? _pollTimer;
  bool _pollRunning = false;

  NotificationsBloc({
    required this.getNotifications,
    required this.getNewAlerts,
    required this.markNotificationRead,
    required this.markAllNotificationsRead,
    this.pollInterval = AppConstants.newAlertsPollInterval,
  }) : super(const NotificationsState()) {
    on<NotificationsRequested>(_onRequested);
    on<NotificationMarkedRead>(_onMarkedRead);
    on<AllNotificationsMarkedRead>(_onAllMarkedRead);
    on<NotificationsPollingStarted>(_onPollingStarted);
    on<NotificationsPollingStopped>(_onPollingStopped);
    on<NewAlertsPolled>(_onNewAlertsPolled);
  }

  /// F03 — load the notification list.
  Future<void> _onRequested(
    NotificationsRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(state.copyWith(status: BlocStatus.loading));
    final result = await getNotifications(const NoParams());
    emit(
      result.match(
        // Keep the previous list on screen.
        (f) => state.copyWith(status: BlocStatus.failure, error: () => f.message),
        (items) => state.copyWith(
          status: BlocStatus.success,
          notifications: items,
          error: () => null,
        ),
      ),
    );
  }

  Future<void> _onMarkedRead(
    NotificationMarkedRead event,
    Emitter<NotificationsState> emit,
  ) async {
    await markNotificationRead(event.id);
    AppNotification read(AppNotification n) => n.id == event.id ? n.markRead() : n;
    emit(state.copyWith(
      notifications: state.notifications.map(read).toList(),
      newAlerts: state.newAlerts.map(read).toList(),
    ));
  }

  Future<void> _onAllMarkedRead(
    AllNotificationsMarkedRead event,
    Emitter<NotificationsState> emit,
  ) async {
    await markAllNotificationsRead(const NoParams());
    AppNotification read(AppNotification n) => n.read ? n : n.markRead();
    emit(state.copyWith(
      notifications: state.notifications.map(read).toList(),
      newAlerts: state.newAlerts.map(read).toList(),
    ));
  }

  /// Signed in: poll F02 every [pollInterval], starting from the event's
  /// `since` (now when null).
  void _onPollingStarted(
    NotificationsPollingStarted event,
    Emitter<NotificationsState> emit,
  ) {
    _pollTimer?.cancel();
    emit(state.copyWith(since: event.since ?? DateTime.now(), polling: true));
    _pollTimer = Timer.periodic(pollInterval, (_) => add(const NewAlertsPolled()));
  }

  /// Signed out: stop polling and forget this user's notifications.
  void _onPollingStopped(
    NotificationsPollingStopped event,
    Emitter<NotificationsState> emit,
  ) {
    _pollTimer?.cancel();
    _pollTimer = null;
    emit(const NotificationsState());
  }

  /// F02 — merge the alerts raised since the last reply; the next poll sends
  /// the reply's server time. On error the same `since` is tried next time.
  Future<void> _onNewAlertsPolled(
    NewAlertsPolled event,
    Emitter<NotificationsState> emit,
  ) async {
    final since = event.since ?? state.since;
    if (since == null || !state.polling || _pollRunning) return;
    _pollRunning = true;
    try {
      final batch = (await getNewAlerts(since)).toNullable();
      // Signed out while the call was running: drop the reply.
      if (batch == null || !state.polling) return;
      final known = {for (final n in state.newAlerts) n.id};
      emit(state.copyWith(
        since: batch.serverTime,
        newAlerts: [
          ...batch.items.where((n) => !known.contains(n.id)),
          ...state.newAlerts,
        ],
      ));
    } finally {
      _pollRunning = false;
    }
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    return super.close();
  }
}
