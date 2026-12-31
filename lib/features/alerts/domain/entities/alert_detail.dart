import 'package:equatable/equatable.dart';

import 'alert.dart';
import 'repeat_alert.dart';

/// D02 — Alert details (GET /alerts/{id}): the Alert plus the technical
/// information at the time of the alert (Annex D §1).
class AlertDetail extends Equatable {
  /// The Alert fields, with status, feedback and remarks.
  final Alert alert;
  final List<AlertParameter> parameters;

  /// Parameter code → value at the time of the alert.
  final Map<String, num> snapshot;

  /// Point machine current curve; empty when not available.
  final List<TracePoint> trace;
  final String? traceLabel;
  final List<TrailEntry> trail;

  /// Designation and name of who gave the feedback.
  final String? feedbackBy;

  /// AI/ML estimate in days (§13.2); null when there is none.
  final int? remainingLifeDays;

  /// Pushes and repeats per level (Annex D §13); empty when not sent.
  final List<AlertEscalationStep> escalation;

  /// Alerts raised for the same asset while this one was open (Annex D §13.1).
  final List<HeldBackAlert> heldBack;

  /// PT / F review still open: JE/SSE decide there, not by "Change feedback".
  final bool reviewOpen;

  const AlertDetail({
    required this.alert,
    required this.parameters,
    required this.snapshot,
    required this.trace,
    required this.traceLabel,
    required this.trail,
    this.feedbackBy,
    this.remainingLifeDays,
    this.escalation = const [],
    this.heldBack = const [],
    this.reviewOpen = false,
  });

  @override
  List<Object?> get props => [
        alert,
        parameters,
        snapshot,
        trace,
        traceLabel,
        trail,
        feedbackBy,
        remainingLifeDays,
        escalation,
        heldBack,
        reviewOpen,
      ];
}

/// One level of the escalation chain with its first push and repeats.
class AlertEscalationStep extends Equatable {
  final EscalationLevel level;
  final bool sent;

  /// First push; null = no time limit set for the level.
  final DateTime? dueAt;
  final int repeatsSent;
  final int? repeatHours;

  /// Next repeat; null when there is none.
  final DateTime? nextAt;
  final List<String> recipients;

  const AlertEscalationStep({
    required this.level,
    required this.sent,
    required this.dueAt,
    required this.repeatsSent,
    required this.repeatHours,
    required this.nextAt,
    required this.recipients,
  });

  @override
  List<Object?> get props =>
      [level, sent, dueAt, repeatsSent, repeatHours, nextAt, recipients];
}

/// Alert not sent to staff because another one was open for the asset.
class HeldBackAlert extends Equatable {
  final DateTime? at;
  final String alertType;
  final String? alertSource;
  final String causeCode;
  final String causeDetail;

  const HeldBackAlert({
    required this.at,
    required this.alertType,
    required this.alertSource,
    required this.causeCode,
    required this.causeDetail,
  });

  @override
  List<Object?> get props => [at, alertType, alertSource, causeCode, causeDetail];
}

/// One parameter of the asset with its limits.
class AlertParameter extends Equatable {
  final String code;
  final String name;
  final String unit;
  final num? min;
  final num? max;

  const AlertParameter({
    required this.code,
    required this.name,
    required this.unit,
    this.min,
    this.max,
  });

  /// True when [value] is below [min] or above [max].
  bool isOutOfLimit(num value) =>
      (min != null && value < min!) || (max != null && value > max!);

  @override
  List<Object?> get props => [code, name, unit, min, max];
}

/// One sample of the current curve: [t] seconds from the start.
class TracePoint extends Equatable {
  final double t;
  final double value;

  const TracePoint({required this.t, required this.value});

  @override
  List<Object?> get props => [t, value];
}

/// One line of the alert trail.
class TrailEntry extends Equatable {
  final DateTime? at;
  final String text;

  /// Who did it; null for system entries.
  final String? by;

  const TrailEntry({required this.at, required this.text, this.by});

  @override
  List<Object?> get props => [at, text, by];
}
