import 'package:equatable/equatable.dart';

import '../../../../core/mock/mock_models.dart';
import 'parameter_def.dart';

/// Telemetry Live: latest values per asset of one asset type.
class TelemetryLive extends Equatable {
  final List<ParameterDef> parameters;
  final List<TelemetryRow> rows;

  const TelemetryLive({required this.parameters, required this.rows});

  @override
  List<Object?> get props => [parameters, rows];
}

/// Latest values of one asset.
class TelemetryRow extends Equatable {
  final String station;
  final String assetTypeCode;
  final String assetNumber;
  final AssetStatus status;

  /// Parameter code → value as display text.
  final Map<String, String> values;
  final DateTime? updatedAt;

  const TelemetryRow({
    required this.station,
    required this.assetTypeCode,
    required this.assetNumber,
    required this.status,
    required this.values,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [station, assetTypeCode, assetNumber, status, values, updatedAt];
}
