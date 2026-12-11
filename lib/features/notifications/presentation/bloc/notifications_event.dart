part of 'notifications_bloc.dart';

sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

/// After sign-in, on opening the Notifications screen and on pull to
/// refresh: load the list (F03).
final class NotificationsRequested extends NotificationsEvent {
  const NotificationsRequested();
}

/// A notification was opened.
final class NotificationMarkedRead extends NotificationsEvent {
  final String id;
  const NotificationMarkedRead(this.id);

  @override
  List<Object?> get props => [id];
}

/// "Mark all read" on the Notifications page.
final class AllNotificationsMarkedRead extends NotificationsEvent {
  const AllNotificationsMarkedRead();
}

/// "Ack and open" on the new failure card (D03, Station users only).
final class NotificationAlertAcknowledged extends NotificationsEvent {
  final String alertId;
  const NotificationAlertAcknowledged(this.alertId);

  @override
  List<Object?> get props => [alertId];
}

/// Signed out: forget this user's notifications.
final class NotificationsCleared extends NotificationsEvent {
  const NotificationsCleared();
}
