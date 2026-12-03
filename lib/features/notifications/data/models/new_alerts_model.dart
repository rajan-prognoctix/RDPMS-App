import '../../../../core/utils/date_formats.dart';
import '../../../alerts/data/models/alert_model.dart';
import '../../domain/entities/app_notification.dart';

/// F02 — new alerts since a time (GET /alerts/new?since=...):
/// `{ "alerts": [ { …Alert } ], "serverTime": "…" }`.
class NewAlertsModel {
  final List<AlertModel> alerts;

  /// Send this as `since` on the next call (API document F02).
  final DateTime serverTime;

  const NewAlertsModel({required this.alerts, required this.serverTime});

  factory NewAlertsModel.fromJson(Map<String, dynamic> json) {
    return NewAlertsModel(
      alerts: [
        for (final e in json['alerts'] as List? ?? const [])
          AlertModel.fromJson(e as Map<String, dynamic>),
      ],
      serverTime: DateFormats.parseApi(json['serverTime']) ?? DateTime.now(),
    );
  }

  /// Id of the notification made from alert [alertId]; the same as the F03
  /// NEW_ALERT item of that alert, so it is never listed twice.
  static String notificationId(String alertId) => 'N-$alertId';

  /// Converts every alert to a "new alert" notification (Annex D §1.1, §3.1).
  List<AppNotification> toNotifications({
    required bool Function(String id) isRead,
  }) => [
    for (final a in alerts)
      AppNotification(
        id: notificationId(a.id),
        kind: a.alertType.toUpperCase() == 'FAILURE'
            ? NotificationKind.sigFailure
            : NotificationKind.sigPredictive,
        time: a.incidence,
        sc: a.station,
        assetNumberCode: a.assetNumber,
        causeCode: a.causeCode,
        detail: a.causeDetail,
        alertId: a.id,
        read: isRead(notificationId(a.id)),
      ),
  ];

  /// Mock reply: pending mock alerts raised after [since] (none when the
  /// mock list is older), in the shape of the API document.
  static NewAlertsModel mock({DateTime? since}) {
    final alerts = AlertModel.mockLiveJson.map(AlertModel.fromJson).where(
      (a) => since == null || a.incidence.isAfter(since),
    );
    return NewAlertsModel(alerts: alerts.toList(), serverTime: DateTime.now());
  }
}
