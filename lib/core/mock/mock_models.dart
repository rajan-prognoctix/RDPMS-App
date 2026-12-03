// Lightweight view models for the UI-only phase.
// These will be replaced by domain entities + repositories when the backend APIs are wired.

// User roles (§11.6) live in core/auth so the app can check permissions.
export '../auth/user_role.dart';

enum AssetStatus { healthy, predictive, failure }

/// alert_type_code (Annex D §1.1)
enum AlertType {
  failure('Failure'),
  predictive('Predictive');

  const AlertType(this.code);
  final String code;
}

/// alert_status_code (Annex D §8)
enum AlertStatus {
  pending('pending'),
  cleared('cleared');

  const AlertStatus(this.code);
  final String code;
}

/// alert_feedback_code (Annex D §6)
enum AlertFeedback {
  t('T', 'True'),
  pt('PT', 'Partially True'),
  f('F', 'False'),
  m('M', 'Maintenance');

  const AlertFeedback(this.code, this.label);
  final String code;
  final String label;
}


class Zone {
  final String zc;
  final String name;
  final List<Division> divisions;
  const Zone(this.zc, this.name, this.divisions);
}

class Division {
  final String dc;
  final String name;
  final List<Station> stations;
  const Division(this.dc, this.name, this.stations);
}

class Station {
  final String sc;
  final String name;
  const Station(this.sc, this.name);
}

class Asset {
  final String zc;
  final String dc;
  final String sc;
  final String assetTypeCode; // Annex A, e.g. EOP, DCT, LED
  final String assetNumberCode; // e.g. PT-101
  final String smmsAssetCode;
  final String make;
  final AssetStatus status;
  final int operations; // for Asset Utilization

  const Asset({
    required this.zc,
    required this.dc,
    required this.sc,
    required this.assetTypeCode,
    required this.assetNumberCode,
    required this.smmsAssetCode,
    required this.make,
    required this.status,
    this.operations = 0,
  });
}

class RdpmsAlert {
  final String id;
  final String zc;
  final String dc;
  final String sc;
  final AlertType type;
  final String assetTypeCode;
  final String assetNumberCode;
  final String causeCode; // Annex C
  final String causeDetail;
  final DateTime incidence;

  // Mutable for the UI-only phase (feedback is captured locally).
  DateTime? rectification;
  AlertStatus status;
  AlertFeedback? feedback;
  DateTime? feedbackTime;
  String? remarks;
  String? maintainerName;
  String? maintainerDesignation;
  String? maintainerMobile;
  bool acknowledged;

  // PT / F review (Annex D §6.1–6.2, §7): vendor remark, then JE/SSE final feedback.
  String? vendorRemarks;
  DateTime? vendorRemarksTime;

  /// Vendor who gave the remark — the RDPMS Application vendor (`vcn`, Annex A ¶16).
  String? vendorName;
  AlertFeedback? finalFeedback;
  String? finalRemarks;
  String? reviewerName;
  String? reviewerDesignation;
  DateTime? reviewTime;

  RdpmsAlert({
    required this.id,
    required this.zc,
    required this.dc,
    required this.sc,
    required this.type,
    required this.assetTypeCode,
    required this.assetNumberCode,
    required this.causeCode,
    required this.causeDetail,
    required this.incidence,
    this.rectification,
    this.status = AlertStatus.pending,
    this.feedback,
    this.feedbackTime,
    this.remarks,
    this.maintainerName,
    this.maintainerDesignation,
    this.maintainerMobile,
    this.acknowledged = false,
    this.vendorRemarks,
    this.vendorRemarksTime,
    this.vendorName,
    this.finalFeedback,
    this.finalRemarks,
    this.reviewerName,
    this.reviewerDesignation,
    this.reviewTime,
  });

  /// When escalation stops: feedback with remarks given (Annex D §13.3), or
  /// the alert cleared; otherwise it is still running.
  DateTime get _escalationStop => feedbackTime ?? rectification ?? DateTime.now();

  /// Higher authorities this alert has already been pushed to (Annex D §13.3),
  /// oldest first. The backend will send these, applying the delays set in
  /// Admin → Configuration (§17 #8–#9). Until then they are worked out from
  /// [escalationSchedule] (hard-coded).
  List<AlertEscalation> get escalations {
    final stop = _escalationStop;
    return [
      for (final s in escalationSchedule)
        if (!incidence.add(s.after).isAfter(stop))
          AlertEscalation(level: s.level, sentAt: incidence.add(s.after)),
    ];
  }

  /// Next authority the alert will go to if no feedback is given, or null
  /// when escalation has stopped or every level has been reached.
  AlertEscalation? get nextEscalation {
    if (status == AlertStatus.cleared || feedback != null) return null;
    final now = DateTime.now();
    for (final s in escalationSchedule) {
      final at = incidence.add(s.after);
      if (at.isAfter(now)) return AlertEscalation(level: s.level, sentAt: at);
    }
    return null;
  }

  bool get isEscalated => escalations.isNotEmpty;

  /// "JE/SE · SSE".
  String get escalatedToText => escalations.map((e) => e.level).join(' · ');

  Duration get duration => (rectification ?? DateTime.now()).difference(incidence);

  /// Feedback that counts: JE/SSE's final feedback once given, else the
  /// maintainer's (Annex D §6, §8).
  AlertFeedback? get effectiveFeedback => finalFeedback ?? feedback;

  /// Maintainer gave PT or F, so the alert goes to vendor and JE/SSE review.
  bool get needsReview => feedback == AlertFeedback.pt || feedback == AlertFeedback.f;

  /// Where this alert is in the PT / F review, or null if it doesn't need one.
  ReviewStage? get reviewStage {
    if (!needsReview) return null;
    if (finalFeedback != null) return ReviewStage.closed;
    if (vendorRemarks == null) return ReviewStage.awaitingVendor;
    return ReviewStage.awaitingReview;
  }
}

/// One push of an alert to a higher authority (Annex D §13.3): JE/SE, SSE,
/// ASTE/DSTE or Higher officer (§17 #14, #19).
class AlertEscalation {
  final String level;
  final DateTime sentAt;

  const AlertEscalation({required this.level, required this.sentAt});
}

/// One step of the escalation chain: push to [level] [after] the alert.
class EscalationStep {
  final String level;
  final Duration after;
  const EscalationStep(this.level, this.after);
}

/// Hard-coded escalation chain (Annex D §13.3 indicative values) until the
/// backend applies the Admin → Configuration values (§17 #8–#9). "Higher
/// officer" has no default in the spec, so it is left out.
const escalationSchedule = <EscalationStep>[
  EscalationStep('JE/SE', Duration(minutes: 30)),
  EscalationStep('SSE', Duration(hours: 1)),
  EscalationStep('ASTE/DSTE', Duration(hours: 2)),
];

/// PT / F review stages (Annex D §6; design W08).
enum ReviewStage {
  awaitingVendor('Awaiting vendor'),
  awaitingReview('Awaiting JE/SSE review'),
  closed('Closed');

  const ReviewStage(this.label);
  final String label;
}

class TelemetryParameter {
  final String code; // parameter_representation_code
  final String name;
  final String paraId;
  final String value;
  final String unit;
  final String? minSafe;
  final String? minFail;
  final AssetStatus status;

  const TelemetryParameter({
    required this.code,
    required this.name,
    required this.paraId,
    required this.value,
    required this.unit,
    this.minSafe,
    this.minFail,
    this.status = AssetStatus.healthy,
  });
}

class MaintenanceMode {
  final String id;
  final String sc;
  final String assetTypeCode;
  final String assetNumberCode;
  final DateTime from;
  final DateTime to;

  const MaintenanceMode({
    required this.id,
    required this.sc,
    required this.assetTypeCode,
    required this.assetNumberCode,
    required this.from,
    required this.to,
  });

  /// Same asset with a new period (Annex D §5.3: modify maintenance time).
  MaintenanceMode copyWith({DateTime? from, DateTime? to}) => MaintenanceMode(
    id: id,
    sc: sc,
    assetTypeCode: assetTypeCode,
    assetNumberCode: assetNumberCode,
    from: from ?? this.from,
    to: to ?? this.to,
  );
}

class HealthFault {
  final String sc;
  final String assetTypeCode;
  final String assetNumberCode;
  final String? faultySensor;
  final String? faultyIot;
  final String? faultyNetwork;
  final String? faultyGateway;

  const HealthFault({
    required this.sc,
    required this.assetTypeCode,
    required this.assetNumberCode,
    this.faultySensor,
    this.faultyIot,
    this.faultyNetwork,
    this.faultyGateway,
  });
}

class HealthAvailability {
  final String sc;
  final String assetTypeCode;
  final int sensors;
  final double sensorAvail;
  final int iots;
  final double iotAvail;
  final int networks;
  final double networkAvail;
  final int gateways;
  final double gatewayAvail;

  const HealthAvailability(
    this.sc,
    this.assetTypeCode,
    this.sensors,
    this.sensorAvail,
    this.iots,
    this.iotAvail,
    this.networks,
    this.networkAvail,
    this.gateways,
    this.gatewayAvail,
  );
}

class EquipmentRoomReading {
  final String sc;
  final String roomTypeCode; // RR, IPS, BATT, MAIN, GEN, OUTDOOR, LOC
  final double temperature;
  final double humidity;
  final bool? doorOpen; // Relay room only

  const EquipmentRoomReading(
    this.sc,
    this.roomTypeCode,
    this.temperature,
    this.humidity, [
    this.doorOpen,
  ]);
}

class StationPerformance {
  final String zc;
  final String dc;
  final String sc;
  final double failAlertPer;
  final double predAlertPer;
  final double actualFailAlertPer;

  const StationPerformance(
    this.zc,
    this.dc,
    this.sc,
    this.failAlertPer,
    this.predAlertPer,
    this.actualFailAlertPer,
  );
}

class DashboardGroup {
  final String title;
  final int healthy;
  final int predictive;
  final int failure;
  const DashboardGroup(this.title, this.healthy, this.predictive, this.failure);
  int get total => healthy + predictive + failure;
}
