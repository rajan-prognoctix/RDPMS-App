import '../../../../core/utils/json_read.dart';
import '../../domain/entities/alert_summary_row.dart';

/// D06 — one row of Alert Summary (POST /alerts/summary): cleared alerts
/// counted per group. A combined field comes back as "-----".
class AlertSummaryRowModel extends AlertSummaryRow {
  const AlertSummaryRowModel({
    required super.zone,
    required super.division,
    required super.station,
    required super.alertType,
    required super.assetTypeName,
    required super.assetNumber,
    required super.cause,
    required super.total,
    required super.trueCount,
    required super.partlyTrue,
    required super.percent,
    super.month,
    super.alertSource,
  });

  factory AlertSummaryRowModel.fromJson(Map<String, dynamic> json) {
    return AlertSummaryRowModel(
      zone: json['zone'] ?? '',
      division: json['division'] ?? '',
      station: json['station'] ?? '',
      alertType: json['alertType'] ?? '',
      assetTypeName: json['assetTypeName'] ?? '',
      assetNumber: json['assetNumber'] ?? '',
      cause: json['cause'] ?? '',
      total: json['total'] ?? 0,
      trueCount: json['trueCount'] ?? 0,
      partlyTrue: json['partlyTrue'] ?? 0,
      percent: (json['percent'] as num? ?? 0).toDouble(),
      month: JsonRead.strOrNull(json['month']),
      alertSource: JsonRead.strOrNull(json['alertSource']),
    );
  }

  static List<AlertSummaryRowModel> listFromJson(Object? json) =>
      (json as List? ?? []).map((e) => AlertSummaryRowModel.fromJson(e)).toList();

  /// Mock reply, in the same shape as the API document.
  static List<AlertSummaryRowModel> mock() => listFromJson(const [
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'alertType': 'FAILURE', 'assetTypeName': 'Point Machine', 'assetNumber': 'PT-101', 'cause': 'PT N OBS', 'total': 1, 'trueCount': 1, 'partlyTrue': 0, 'percent': 100.0},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'alertType': 'FAILURE', 'assetTypeName': 'Point Machine', 'assetNumber': 'PT-103', 'cause': 'PT R OBS', 'total': 1, 'trueCount': 0, 'partlyTrue': 0, 'percent': 0.0},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'alertType': 'FAILURE', 'assetTypeName': 'Main Signal', 'assetNumber': 'S-11', 'cause': 'SIG RG VOLT/CURR FAIL', 'total': 1, 'trueCount': 0, 'partlyTrue': 0, 'percent': 0.0},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'alertType': 'PREDICTIVE', 'assetTypeName': 'Point Machine', 'assetNumber': 'PT-104', 'cause': 'PT N TIME HIGH', 'total': 1, 'trueCount': 1, 'partlyTrue': 0, 'percent': 100.0},
        {'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ', 'alertType': 'PREDICTIVE', 'assetTypeName': 'DC Track Circuit', 'assetNumber': 'TC-101', 'cause': 'TC TFC O/P VOLT LOW', 'total': 1, 'trueCount': 0, 'partlyTrue': 1, 'percent': 100.0},      ]);
}
