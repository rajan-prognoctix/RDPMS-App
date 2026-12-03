import '../../../../core/mock/mock_data.dart';
import '../../../../core/mock/mock_models.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/utils/date_formats.dart';
import '../../domain/entities/telemetry_live.dart';
import 'parameter_def_model.dart';
import 'telemetry_mock_json.dart';

/// G01 — Telemetry Live (POST /telemetry/live): latest values per asset of
/// one asset type.
class TelemetryLiveModel extends TelemetryLive {
  const TelemetryLiveModel({required super.parameters, required super.rows});

  factory TelemetryLiveModel.fromJson(Map<String, dynamic> json) {
    return TelemetryLiveModel(
      parameters: ParameterDefModel.listFromJson(json['parameters']),
      rows: (json['rows'] as List? ?? []).map((e) => TelemetryRowModel.fromJson(e)).toList(),
    );
  }

  /// Mock reply for [request], in the same shape as the API document.
  factory TelemetryLiveModel.mock(SearchFilterRequest request) {
    final assetType = request.assetType.firstOrNull ?? 'EOP';
    final assets = MockData.assets.where((a) =>
        a.assetTypeCode == assetType &&
        (request.station.isEmpty || request.station.contains(a.sc)) &&
        (request.assetNumber.isEmpty ||
            request.assetNumber.any((n) => n.station == a.sc && n.asset == a.assetNumberCode)));

    return TelemetryLiveModel.fromJson({
      'parameters': TelemetryMockJson.parametersFor(assetType),
      'rows': [
        for (final a in assets)
          {
            'station': a.sc,
            'assetTypeCode': a.assetTypeCode,
            'assetNumber': a.assetNumberCode,
            'status': a.status.name.toUpperCase(),
            'values': TelemetryMockJson.valuesFor(assetType),
            'updatedAt': DateFormats.api(DateTime.now()),
          },
      ],
    });
  }
}

/// Latest values of one asset. `values`: the API sends a number or text.
class TelemetryRowModel extends TelemetryRow {
  const TelemetryRowModel({
    required super.station,
    required super.assetTypeCode,
    required super.assetNumber,
    required super.status,
    required super.values,
    super.updatedAt,
  });

  factory TelemetryRowModel.fromJson(Map<String, dynamic> json) {
    return TelemetryRowModel(
      station: json['station'] ?? '',
      assetTypeCode: json['assetTypeCode'] ?? '',
      assetNumber: json['assetNumber'] ?? '',
      status: parseAssetStatus(json['status']),
      values: valuesFromJson(json['values']),
      updatedAt: DateFormats.parseApi(json['updatedAt']),
    );
  }
}

/// API status HEALTHY / PREDICTIVE / FAILURE → [AssetStatus].
AssetStatus parseAssetStatus(Object? value) => switch (value) {
      'FAILURE' => AssetStatus.failure,
      'PREDICTIVE' => AssetStatus.predictive,
      _ => AssetStatus.healthy,
    };

/// `values` object → code → display text.
Map<String, String> valuesFromJson(Object? json) => {
      for (final e in (json as Map? ?? {}).entries)
        if (e.value != null) e.key.toString(): e.value.toString(),
    };
