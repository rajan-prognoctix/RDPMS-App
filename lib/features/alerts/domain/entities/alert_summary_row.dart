import 'package:equatable/equatable.dart';

/// D06 — one row of Alert Summary (POST /alerts/summary): cleared alerts
/// counted per group. A combined field comes back as "-----".
class AlertSummaryRow extends Equatable {
  /// "yyyy-MM" on a month-wise search; null otherwise.
  final String? month;
  final String zone;
  final String division;
  final String station;

  /// "FAILURE", "PREDICTIVE" or "-----".
  final String alertType;
  /// "LOGIC", "AI_ML" or "-----"; null when not sent.
  final String? alertSource;
  final String assetTypeName;
  final String assetNumber;
  final String cause;
  final int total;
  final int trueCount;
  final int partlyTrue;

  /// (trueCount + partlyTrue) × 100 / total.
  final double percent;

  const AlertSummaryRow({
    required this.zone,
    required this.division,
    required this.station,
    required this.alertType,
    required this.assetTypeName,
    required this.assetNumber,
    required this.cause,
    required this.total,
    required this.trueCount,
    required this.partlyTrue,
    required this.percent,
    this.month,
    this.alertSource,
  });

  @override
  List<Object?> get props => [
        zone,
        division,
        station,
        alertType,
        assetTypeName,
        assetNumber,
        cause,
        total,
        trueCount,
        partlyTrue,
        percent,
        month,
        alertSource,
      ];
}
