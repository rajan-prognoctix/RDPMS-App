import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/health_summary_row.dart';
import 'health_mock_json.dart';

/// H03 — RDPMS Health Summary (POST /health/summary): % availability of
/// sensors, IoTs, network and gateways in a period. A combined field is "-----".
class HealthSummaryRowModel extends HealthSummaryRow {
  const HealthSummaryRowModel({
    required super.zone,
    required super.division,
    required super.station,
    required super.assetTypeName,
    required super.sensors,
    required super.sensorPct,
    required super.iots,
    required super.iotPct,
    required super.network,
    required super.networkPct,
    required super.gateways,
    required super.gatewayPct,
  });

  factory HealthSummaryRowModel.fromJson(Map<String, dynamic> json) {
    double pct(String key) => (json[key] as num? ?? 0).toDouble();
    return HealthSummaryRowModel(
      zone: json['zone'] ?? '',
      division: json['division'] ?? '',
      station: json['station'] ?? '',
      assetTypeName: json['assetTypeName'] ?? '',
      sensors: json['sensors'] ?? 0,
      sensorPct: pct('sensorPct'),
      iots: json['iots'] ?? 0,
      iotPct: pct('iotPct'),
      network: json['network'] ?? 0,
      networkPct: pct('networkPct'),
      gateways: json['gateways'] ?? 0,
      gatewayPct: pct('gatewayPct'),
    );
  }

  static List<HealthSummaryRowModel> listFromJson(Object? json) =>
      (json as List? ?? []).map((e) => HealthSummaryRowModel.fromJson(e)).toList();

  /// Mock reply for [request], in the same shape as the API document.
  static List<HealthSummaryRowModel> mockList(SearchFilterRequest request) =>
      listFromJson(HealthMockJson.summary(request));
}
