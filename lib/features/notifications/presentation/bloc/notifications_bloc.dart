import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/auth/user_role.dart';
import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../alerts/domain/usecases/alerts_usecases.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/usecases/notification_usecases.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

/// App-wide notifications, so the app-bar bell shows the unread count on
/// every tab and the Notifications page shares the same list.
///
/// F03 gives the list. New / live alerts will arrive through SignalR (F04),
/// not built yet.
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final GetNotifications getNotifications;
  final MarkNotificationRead markNotificationRead;
  final MarkAllNotificationsRead markAllNotificationsRead;
  final AcknowledgeAlert acknowledgeAlert;

  NotificationsBloc({
    required this.getNotifications,
    required this.markNotificationRead,
    required this.markAllNotificationsRead,
    required this.acknowledgeAlert,
  }) : super(const NotificationsState()) {
    on<NotificationsRequested>(_onRequested);
    on<NotificationMarkedRead>(_onMarkedRead);
    on<AllNotificationsMarkedRead>(_onAllMarkedRead);
    on<NotificationAlertAcknowledged>(_onAcknowledged);
    on<NotificationsCleared>(_onCleared);
  }

  /// F03 — load the notification list.
  Future<void> _onRequested(
    NotificationsRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    // Step 1: show the loader.
    emit(state.copyWith(status: BlocStatus.loading));
    // Step 2: call the API.
    final result = await getNotifications(const NoParams());
    // Step 3: show the list, or the error (keeping the previous list).
    emit(
      result.match(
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
    emit(state.copyWith(
      notifications: [
        for (final n in state.notifications) n.id == event.id ? n.markRead() : n,
      ],
    ));
  }

  Future<void> _onAllMarkedRead(
    AllNotificationsMarkedRead event,
    Emitter<NotificationsState> emit,
  ) async {
    await markAllNotificationsRead(const NoParams());
    emit(state.copyWith(
      notifications: [
        for (final n in state.notifications) n.read ? n : n.markRead(),
      ],
    ));
  }

  /// D03 — Ack. The page opens the alert on success, or shows the error.
  Future<void> _onAcknowledged(
    NotificationAlertAcknowledged event,
    Emitter<NotificationsState> emit,
  ) async {
    // Step 1: show the loader on the button.
    emit(state.copyWith(
      ackStatus: BlocStatus.loading,
      ackAlertId: () => event.alertId,
      ackError: () => null,
    ));
    // Step 2: call the API.
    final result = await acknowledgeAlert(event.alertId);
    // Step 3: put the result in the state.
    final error = result.getLeft().toNullable()?.message;
    emit(state.copyWith(
      ackStatus: error == null ? BlocStatus.success : BlocStatus.failure,
      ackError: () => error,
    ));
  }

  /// Signed out: forget this user's notifications.
  void _onCleared(NotificationsCleared event, Emitter<NotificationsState> emit) {
    emit(const NotificationsState());
  }
}
