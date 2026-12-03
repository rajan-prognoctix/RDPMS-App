import 'package:equatable/equatable.dart';

import '../../../../core/auth/user_role.dart';
import '../../../../core/utils/date_formats.dart';

/// Alert kinds sent to mobile (Annex D §1). [title] is the message heading
/// exactly as Annex D §3 writes it.
enum NotificationKind {
  // Signalling asset alerts (D §1.1, §3.1)
  sigFailure('Sig failure Alert'),
  sigPredictive('Sig predictive Alert'),

  // RDPMS health alerts (D §1.2, §3.2)
  sensorFailure('Sensor failure Alert'),
  iotFailure('IoT failure Alert'),
  stngwFailure('Stngw failure Alert'),
  networkFailure('Network failure Alert'),

  // Maintenance mode reminder (D §1.3, §5)
  maintenanceModeActive('Maintenance mode Active Alert'),

  // Unauthorised access / unknown login (§2.5, D §19) — for users with Admin access.
  security('Unauthorised access Alert');

  const NotificationKind(this.title);
  final String title;

  bool get isSignalling => this == sigFailure || this == sigPredictive;

  bool get isHealth =>
      this == sensorFailure || this == iotFailure || this == stngwFailure || this == networkFailure;

  /// Who receives this kind (D §1, §5, §19):
  /// - signalling and RDPMS health alerts: everyone who can monitor;
  /// - maintenance mode reminders: the maintainer (Station users);
  /// - security alerts: users with Admin access (HQ, Division).
  bool visibleTo(UserRole role) => switch (this) {
        maintenanceModeActive => role.canControl,
        security => role.canOpenAdmin,
        _ => true,
      };
}

/// One alert notification received on mobile (Annex D §1–§3, §13).
class AppNotification extends Equatable {
  final String id;
  final NotificationKind kind;

  /// Station code; null for alerts not tied to one station (security).
  final String? sc;
  final DateTime time;
  final String? assetNumberCode;

  /// `cause_code` (signalling alerts) — shown as received; the list is open.
  final String? causeCode;

  /// Readable text: `cause_detail`, sensor `para`, `net_des` or event details.
  final String? detail;

  /// Alert to open on tap (signalling alerts).
  final String? alertId;

  /// 0 = first push; n = n-th repeat (D §13.2 — interval set in Admin → Configuration).
  final int repeatCount;

  /// Higher hierarchy this push was escalated to (D §13.3, e.g. "JE/SE"), else null.
  final String? escalatedTo;
  final bool read;

  const AppNotification({
    required this.id,
    required this.kind,
    required this.time,
    this.sc,
    this.assetNumberCode,
    this.causeCode,
    this.detail,
    this.alertId,
    this.repeatCount = 0,
    this.escalatedTo,
    this.read = false,
  });

  bool get isRepeat => repeatCount > 0;

  /// Message in the Annex D §3 standard format, e.g.
  /// `"PRYJ", 15:35/13.12.25, "PT-101", "PT N OBS"`.
  String get message {
    String q(String s) => '"$s"';
    final parts = <String>[
      if (sc != null) q(sc!),
      DateFormats.alertMessage(time),
      if (assetNumberCode != null && kind != NotificationKind.stngwFailure) q(assetNumberCode!),
      if (kind.isSignalling && causeCode != null) q(causeCode!),
      if (kind == NotificationKind.sensorFailure && detail != null) 'para: $detail',
      if (kind == NotificationKind.networkFailure && detail != null) q(detail!),
    ];
    return parts.join(', ');
  }

  AppNotification markRead() => AppNotification(
        id: id,
        kind: kind,
        time: time,
        sc: sc,
        assetNumberCode: assetNumberCode,
        causeCode: causeCode,
        detail: detail,
        alertId: alertId,
        repeatCount: repeatCount,
        escalatedTo: escalatedTo,
        read: true,
      );

  @override
  List<Object?> get props =>
      [id, kind, sc, time, assetNumberCode, causeCode, detail, alertId, repeatCount, escalatedTo, read];
}
