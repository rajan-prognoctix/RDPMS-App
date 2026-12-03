import '../../../../core/utils/date_formats.dart';
import '../../domain/entities/app_notification.dart';

/// One item of F03 — notification list (GET /notifications?since=...).
///
/// API document fields: id, at, kind, alertId, text. The other fields
/// (alertType, station, assetNumber, causeCode, repeatCount, escalatedTo) are
/// needed to show the Annex D §3 message and are requested from the backend;
/// they are optional here.
class NotificationModel {
  final String id;
  final DateTime at;

  /// NEW_ALERT, REPEAT_ALERT, ESCALATION, MAINTENANCE_REMINDER (API document),
  /// plus SENSOR_FAILURE, IOT_FAILURE, GATEWAY_FAILURE, NETWORK_FAILURE and
  /// SECURITY for the Annex D §1.2 / §19 alerts.
  final String kind;
  final String? alertId;
  final String text;
  final String? alertType;
  final String? station;
  final String? assetNumber;
  final String? causeCode;
  final int repeatCount;
  final String? escalatedTo;

  const NotificationModel({
    required this.id,
    required this.at,
    required this.kind,
    required this.text,
    this.alertId,
    this.alertType,
    this.station,
    this.assetNumber,
    this.causeCode,
    this.repeatCount = 0,
    this.escalatedTo,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      at: DateFormats.parseApi(json['at']) ?? DateTime.now(),
      kind: json['kind'] ?? '',
      alertId: json['alertId'],
      text: json['text'] ?? '',
      alertType: json['alertType'],
      station: json['station'],
      assetNumber: json['assetNumber'],
      causeCode: json['causeCode'],
      repeatCount: json['repeatCount'] ?? (json['kind'] == 'REPEAT_ALERT' ? 1 : 0),
      escalatedTo: json['escalatedTo'],
    );
  }

  /// Converts to the item the Notifications page shows.
  AppNotification toNotification({required bool read}) => AppNotification(
        id: id,
        kind: _kind,
        time: at,
        sc: station,
        assetNumberCode: assetNumber,
        causeCode: causeCode,
        detail: text,
        alertId: alertId,
        repeatCount: repeatCount,
        escalatedTo: escalatedTo,
        read: read,
      );

  NotificationKind get _kind => switch (kind) {
        'MAINTENANCE_REMINDER' => NotificationKind.maintenanceModeActive,
        'SENSOR_FAILURE' => NotificationKind.sensorFailure,
        'IOT_FAILURE' => NotificationKind.iotFailure,
        'GATEWAY_FAILURE' => NotificationKind.stngwFailure,
        'NETWORK_FAILURE' => NotificationKind.networkFailure,
        'SECURITY' => NotificationKind.security,
        _ => alertType?.toUpperCase() == 'PREDICTIVE'
            ? NotificationKind.sigPredictive
            : NotificationKind.sigFailure,
      };

  /// Mock reply, in the same shape as the API document (newest first).
  static List<NotificationModel> mockList() {
    final now = DateTime.now();
    String ago(Duration d) => DateFormats.api(now.subtract(d));
    final json = <Map<String, dynamic>>[
      {
        'id': 'N-A1001-rep1', 'at': ago(const Duration(minutes: 2)), 'kind': 'REPEAT_ALERT',
        'alertId': 'A1001', 'text': 'Feedback and remarks are pending.',
        'alertType': 'FAILURE', 'station': 'PRYJ', 'assetNumber': 'PT-101', 'causeCode': 'PT N OBS',
        'repeatCount': 1,
      },
      {
        'id': 'N-M1', 'at': ago(const Duration(minutes: 5)), 'kind': 'MAINTENANCE_REMINDER',
        'text': 'Maintenance mode is still active. Clear it once the work is done.',
        'station': 'PRYJ', 'assetNumber': 'PT-103',
      },
      {
        'id': 'N-A1006', 'at': ago(const Duration(minutes: 18)), 'kind': 'NEW_ALERT',
        'alertId': 'A1006', 'text': 'Track Ckt No. TC-21 failed. TR current is OK but TR relay may be defective.',
        'alertType': 'FAILURE', 'station': 'MJA', 'assetNumber': 'TC-21', 'causeCode': 'TC TR RELAY DEFECT',
      },
      {
        'id': 'N-H-PRYJ-PT-101', 'at': ago(const Duration(minutes: 25)), 'kind': 'SENSOR_FAILURE',
        'text': 'IPT R (current sensor)', 'station': 'PRYJ', 'assetNumber': 'PT-101',
      },
      {
        'id': 'N-A1001', 'at': ago(const Duration(minutes: 42)), 'kind': 'NEW_ALERT',
        'alertId': 'A1001',
        'text': 'Point No. PT-101 failed in Normal. Normal indication voltage at Loc failed OR point in obstruction.',
        'alertType': 'FAILURE', 'station': 'PRYJ', 'assetNumber': 'PT-101', 'causeCode': 'PT N OBS',
      },
      {
        'id': 'N-A1002-esc-JE/SE', 'at': ago(const Duration(minutes: 45)), 'kind': 'ESCALATION',
        'alertId': 'A1002', 'text': 'Sig No. S-1 HG aspect failed. Voltage of HPR failed.',
        'alertType': 'FAILURE', 'station': 'PRYJ', 'assetNumber': 'S-1', 'causeCode': 'SIG HG HPR VOLT FAIL',
        'escalatedTo': 'JE/SE',
      },
      {
        'id': 'N-H-PRYJ-TC-12', 'at': ago(const Duration(minutes: 75)), 'kind': 'IOT_FAILURE',
        'text': 'IoT LB-3 (TC-12)', 'station': 'PRYJ', 'assetNumber': 'TC-12',
      },
      {
        'id': 'N-A1002', 'at': ago(const Duration(hours: 1, minutes: 15)), 'kind': 'NEW_ALERT',
        'alertId': 'A1002', 'text': 'Sig No. S-1 HG aspect failed. Voltage of HPR failed.',
        'alertType': 'FAILURE', 'station': 'PRYJ', 'assetNumber': 'S-1', 'causeCode': 'SIG HG HPR VOLT FAIL',
      },
      {
        'id': 'N-H-MJA-LC-41', 'at': ago(const Duration(hours: 2, minutes: 5)), 'kind': 'NETWORK_FAILURE',
        'text': '4G link LC-41 gate hut', 'station': 'MJA', 'assetNumber': 'LC-41',
      },
      {
        'id': 'N-A1003', 'at': ago(const Duration(hours: 3, minutes: 5)), 'kind': 'NEW_ALERT',
        'alertId': 'A1003', 'text': 'Predictive alert for PT-102. Normal operation time high.',
        'alertType': 'PREDICTIVE', 'station': 'PRYJ', 'assetNumber': 'PT-102', 'causeCode': 'PT N TIME HIGH',
      },
      {
        'id': 'N-H-MJA-GW', 'at': ago(const Duration(hours: 2, minutes: 55)), 'kind': 'GATEWAY_FAILURE',
        'text': 'Station Gateway 01', 'station': 'MJA',
      },
      {
        'id': 'N-SEC-1', 'at': ago(const Duration(hours: 4)), 'kind': 'SECURITY',
        'text': 'Sign-in attempt by an unknown user from an unregistered device. See Admin → Audit log.',
      },
    ];
    return json.map(NotificationModel.fromJson).toList();
  }
}
