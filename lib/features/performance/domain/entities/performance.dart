import 'package:equatable/equatable.dart';

/// One Performance row: the three measures of Cl. 14 for a station (or
/// "-----" when combined).
///
/// - failurePct = (T + PT) failure alerts × 100 / failure alerts raised.
/// - predictivePct = (T + PT) predictive alerts × 100 / predictive alerts raised.
/// - actualPct = actual failures alerted with T + PT × 100 / actual failures entered (K03).
class Performance extends Equatable {
  /// "yyyy-MM" on a month-wise search; null otherwise.
  final String? month;
  final String zone;
  final String division;
  final String station;
  final int failureAlerts;
  final int failureTrue;
  final double failurePct;
  final int predictiveAlerts;
  final int predictiveTrue;
  final double predictivePct;
  final int actualFailures;
  final int actualAlerted;
  final double actualPct;

  const Performance({
    required this.zone,
    required this.division,
    required this.station,
    required this.failureAlerts,
    required this.failureTrue,
    required this.failurePct,
    required this.predictiveAlerts,
    required this.predictiveTrue,
    required this.predictivePct,
    required this.actualFailures,
    required this.actualAlerted,
    required this.actualPct,
    this.month,
  });

  @override
  List<Object?> get props => [
        zone,
        division,
        station,
        failureAlerts,
        failureTrue,
        failurePct,
        predictiveAlerts,
        predictiveTrue,
        predictivePct,
        actualFailures,
        actualAlerted,
        actualPct,
        month,
      ];
}
