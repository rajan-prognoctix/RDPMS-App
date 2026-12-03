import 'dart:math' as math;

import '../../../../core/network/search_filter_request.dart';
import '../../../../core/utils/date_formats.dart';
import '../../domain/entities/telemetry_history.dart';
import 'parameter_def_model.dart';
import 'telemetry_live_model.dart';
import 'telemetry_mock_json.dart';

/// G02 — Telemetry History (POST /telemetry/history): time-stamped readings
/// in a period, oldest first.
class TelemetryHistoryModel extends TelemetryHistory {
  const TelemetryHistoryModel({required super.parameters, required super.rows});

  factory TelemetryHistoryModel.fromJson(Map<String, dynamic> json) {
    return TelemetryHistoryModel(
      parameters: ParameterDefModel.listFromJson(json['parameters']),
      rows: (json['rows'] as List? ?? []).map((e) => TelemetryReadingModel.fromJson(e)).toList(),
    );
  }

  /// Mock reply for [request]: 48 readings spread over From … To around the
  /// live mock values, in the same shape as the API document.
  factory TelemetryHistoryModel.mock(SearchFilterRequest request) {
    const points = 48;
    final assetType = request.assetType.firstOrNull ?? 'EOP';
    final asset = request.assetNumber.firstOrNull;
    final to = request.to ?? DateTime.now();
    final from = request.from ?? to.subtract(const Duration(days: 2));
    final step = to.difference(from) ~/ (points - 1);
    final latest = TelemetryMockJson.valuesFor(assetType);
    final random = math.Random(assetType.hashCode);

    Object drift(Object value, int i) {
      if (value is! num) return value;
      final base = value.toDouble();
      final trend = (i / points - 1) * -0.04 * base;
      final noise = (random.nextDouble() - 0.5) * 0.04 * base;
      return double.parse((base + trend + noise).toStringAsFixed(2));
    }

    return TelemetryHistoryModel.fromJson({
      'parameters': TelemetryMockJson.parametersFor(assetType),
      'rows': [
        for (var i = 0; i < points; i++)
          {
            'at': DateFormats.api(from.add(step * i)),
            'station': asset?.station ?? request.station.firstOrNull ?? '',
            'assetNumber': asset?.asset ?? '',
            'values': {for (final e in latest.entries) e.key: drift(e.value, i)},
          },
      ],
    });
  }
}

/// One time-stamped reading of an asset.
class TelemetryReadingModel extends TelemetryReading {
  const TelemetryReadingModel({
    required super.at,
    required super.station,
    required super.assetNumber,
    required super.values,
  });

  factory TelemetryReadingModel.fromJson(Map<String, dynamic> json) {
    return TelemetryReadingModel(
      at: DateFormats.parseApi(json['at']),
      station: json['station'] ?? '',
      assetNumber: json['assetNumber'] ?? '',
      values: valuesFromJson(json['values']),
    );
  }
}
