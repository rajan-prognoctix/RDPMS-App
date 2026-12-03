import 'package:equatable/equatable.dart';

import 'alert.dart';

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

  const AlertDetail({
    required this.alert,
    required this.parameters,
    required this.snapshot,
    required this.trace,
    required this.traceLabel,
    required this.trail,
  });

  @override
  List<Object?> get props => [alert, parameters, snapshot, trace, traceLabel, trail];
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

  const TrailEntry({required this.at, required this.text});

  @override
  List<Object?> get props => [at, text];
}
