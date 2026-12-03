import 'package:equatable/equatable.dart';

import 'app_notification.dart';

/// Result of F02 (new alerts since a time) as notifications.
class NewAlerts extends Equatable {
  final List<AppNotification> items;

  /// Server time of the reply: the `since` of the next poll.
  final DateTime serverTime;

  const NewAlerts({required this.items, required this.serverTime});

  @override
  List<Object?> get props => [items, serverTime];
}
