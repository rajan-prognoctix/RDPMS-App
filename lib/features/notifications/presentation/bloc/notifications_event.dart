part of 'notifications_bloc.dart';

sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

/// App start, after sign-in and pull to refresh: load the list (F03).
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

/// Signed in: start polling F02 for new alerts raised after [since]
/// (now when null).
final class NotificationsPollingStarted extends NotificationsEvent {
  final DateTime? since;
  const NotificationsPollingStarted({this.since});

  @override
  List<Object?> get props => [since];
}

/// Signed out: stop polling and clear the list.
final class NotificationsPollingStopped extends NotificationsEvent {
  const NotificationsPollingStopped();
}

/// One F02 poll (sent by the poll timer, or on demand, e.g. when the app is
/// back in the foreground). [since] = null uses the last server time received.
final class NewAlertsPolled extends NotificationsEvent {
  final DateTime? since;
  const NewAlertsPolled({this.since});

  @override
  List<Object?> get props => [since];
}
