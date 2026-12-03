import 'package:equatable/equatable.dart';

import 'parameter_def.dart';

/// Telemetry History: time-stamped readings in a period, oldest first.
class TelemetryHistory extends Equatable {
  final List<ParameterDef> parameters;
  final List<TelemetryReading> rows;

  const TelemetryHistory({required this.parameters, required this.rows});

  @override
  List<Object?> get props => [parameters, rows];
}

/// One time-stamped reading of an asset.
class TelemetryReading extends Equatable {
  final DateTime? at;
  final String station;
  final String assetNumber;

  /// Parameter code → value as display text.
  final Map<String, String> values;

  const TelemetryReading({
    required this.at,
    required this.station,
    required this.assetNumber,
    required this.values,
  });

  @override
  List<Object?> get props => [at, station, assetNumber, values];
}
