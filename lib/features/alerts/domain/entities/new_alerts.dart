import 'package:equatable/equatable.dart';

import 'alert.dart';

/// F02 — alerts raised after a given time (polling for new alerts).
class NewAlerts extends Equatable {
  final List<Alert> alerts;

  /// Server time of the reply; send it as `since` in the next poll so no
  /// alert is missed because of a wrong phone clock.
  final DateTime? serverTime;

  const NewAlerts({required this.alerts, this.serverTime});

  @override
  List<Object?> get props => [alerts, serverTime];
}
