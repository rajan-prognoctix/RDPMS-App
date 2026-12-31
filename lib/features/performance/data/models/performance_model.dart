import '../../../../core/utils/json_read.dart';
import '../../domain/entities/performance.dart';

/// K01 — one Performance row (POST /performance): the three measures of
/// Cl. 14 for a station (or "-----" when combined).
///
/// - failurePct = (T + PT) failure alerts × 100 / failure alerts raised.
/// - predictivePct = (T + PT) predictive alerts × 100 / predictive alerts raised.
/// - actualPct = actual failures alerted with T + PT × 100 / actual failures entered (K03).
class PerformanceModel extends Performance {
  const PerformanceModel({
    required super.zone,
    required super.division,
    required super.station,
    required super.failureAlerts,
    required super.failureTrue,
    required super.failurePct,
    required super.predictiveAlerts,
    required super.predictiveTrue,
    required super.predictivePct,
    required super.actualFailures,
    required super.actualAlerted,
    required super.actualPct,
    super.month,
  });

  factory PerformanceModel.fromJson(Map<String, dynamic> json) {
    return PerformanceModel(
      zone: json['zone'] ?? '',
      division: json['division'] ?? '',
      station: json['station'] ?? '',
      failureAlerts: json['failureAlerts'] ?? 0,
      failureTrue: json['failureTrue'] ?? 0,
      failurePct: (json['failurePct'] as num? ?? 0).toDouble(),
      predictiveAlerts: json['predictiveAlerts'] ?? 0,
      predictiveTrue: json['predictiveTrue'] ?? 0,
      predictivePct: (json['predictivePct'] as num? ?? 0).toDouble(),
      actualFailures: json['actualFailures'] ?? 0,
      actualAlerted: json['actualAlerted'] ?? 0,
      actualPct: (json['actualPct'] as num? ?? 0).toDouble(),
      month: JsonRead.strOrNull(json['month']),
    );
  }

  /// Reads the reply array.
  static List<PerformanceModel> listFromJson(dynamic data) =>
      (data as List).map((e) => PerformanceModel.fromJson(e)).toList();

  /// Mock reply, in the same shape as the API document.
  static List<PerformanceModel> mock() => listFromJson(const <Map<String, dynamic>>[
        {
          'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ',
          'failureAlerts': 33, 'failureTrue': 25, 'failurePct': 75.76,
          'predictiveAlerts': 67, 'predictiveTrue': 52, 'predictivePct': 77.61,
          'actualFailures': 49, 'actualAlerted': 39, 'actualPct': 79.59,
        },
        {
          'zone': 'NCR', 'division': 'PYRJ', 'station': 'MJA',
          'failureAlerts': 22, 'failureTrue': 15, 'failurePct': 68.18,
          'predictiveAlerts': 12, 'predictiveTrue': 7, 'predictivePct': 58.33,
          'actualFailures': 31, 'actualAlerted': 22, 'actualPct': 70.97,
        },
        {
          'zone': 'NR', 'division': 'LKO', 'station': 'LKO',
          'failureAlerts': 28, 'failureTrue': 23, 'failurePct': 82.14,
          'predictiveAlerts': 37, 'predictiveTrue': 24, 'predictivePct': 64.86,
          'actualFailures': 60, 'actualAlerted': 53, 'actualPct': 88.33,
        },
        {
          'zone': 'NR', 'division': 'LKO', 'station': 'BBK',
          'failureAlerts': 20, 'failureTrue': 11, 'failurePct': 55.0,
          'predictiveAlerts': 49, 'predictiveTrue': 30, 'predictivePct': 61.22,
          'actualFailures': 82, 'actualAlerted': 49, 'actualPct': 59.76,
        },
      ]);
}
