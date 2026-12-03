import '../../../../core/utils/date_formats.dart';
import '../../domain/entities/audit_event.dart';

/// L05 — one audit log row (POST /admin/audit, body `{ from, to }`):
/// `{ at, userId, event, device, result }`, newest first.
/// `source` is an extra optional field (not in the API document).
class AuditEventModel extends AuditEvent {
  const AuditEventModel({
    required super.time,
    required super.userId,
    required super.event,
    super.source,
    required super.device,
    required super.result,
  });

  factory AuditEventModel.fromJson(Map<String, dynamic> json) {
    return AuditEventModel(
      time: DateFormats.parseApi(json['at']) ?? DateTime.now(),
      userId: json['userId'] ?? 'unknown',
      event: json['event'] ?? '',
      source: json['source'],
      device: json['device'] ?? '',
      result: switch (json['result']) {
        'BLOCKED' => AuditResult.blocked,
        'WARNED' => AuditResult.warned,
        _ => AuditResult.logged,
      },
    );
  }

  /// Reads the L05 list.
  static List<AuditEventModel> listFromJson(dynamic data) =>
      (data as List).map((e) => AuditEventModel.fromJson(e)).toList();

  /// Body of POST /admin/audit.
  static Map<String, dynamic> requestJson({required DateTime from, required DateTime to}) => {
        'from': DateFormats.api(from),
        'to': DateFormats.api(to),
      };

  /// Mock reply, in the same shape as the API document.
  static List<AuditEventModel> mock() {
    final now = DateTime.now();
    Map<String, dynamic> e(Duration ago, String user, String event, String source, String device, String result) => {
          'at': DateFormats.api(now.subtract(ago)),
          'userId': user,
          'event': event,
          'device': device,
          'result': result,
          'source': source,
        };
    return listFromJson([
      e(const Duration(minutes: 25), 'esm.pryj.1', 'Sign-in from a second mobile', 'RDPMS App', 'Android · new device', 'BLOCKED'),
      e(const Duration(minutes: 40), 'unknown', 'Wrong password × 5', 'RDPMS App', '10.12.4.88', 'BLOCKED'),
      e(const Duration(hours: 2), 'dste.pyrj', 'Opened Admin page without permission', 'RDPMS App', '10.12.2.14', 'BLOCKED'),
      e(const Duration(hours: 3), 'guest.rdso', 'Disabled account tried to sign in', 'RDPMS App', '10.12.9.3', 'BLOCKED'),
      e(const Duration(hours: 4), 'sse.sig.pryj', 'OTP entered wrong twice', 'RDPMS App', 'iOS · registered', 'WARNED'),
      e(const Duration(hours: 5), 'unknown', 'Mobile number not authorised', 'RDPMS App', 'Android · unknown', 'BLOCKED'),
      e(const Duration(days: 1, hours: 2), 'unknown', 'Unauthorised laptop connection on config port', 'Station Gateway PRYJ-01', 'Laptop · 192.168.1.40', 'BLOCKED'),
      e(const Duration(days: 1, hours: 6), 'je.sig.mja', 'Session ended — signed in on another desktop', 'RDPMS App', '10.12.6.40', 'LOGGED'),
      e(const Duration(days: 2), 'cste.ncr', 'Changed parameter #10: Repeat Failure alert frequency to Maintainer', 'RDPMS App', '10.12.1.2', 'LOGGED'),
      e(const Duration(days: 3), 'unknown', 'Firmware access attempt without certificate', 'IoT LB-3', 'Local port', 'BLOCKED'),
      e(const Duration(days: 4), 'cste.ncr', 'Device reset by HQ for esm.bmu.1', 'RDPMS App', '—', 'LOGGED'),
    ]);
  }
}
