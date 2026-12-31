import 'package:equatable/equatable.dart';

/// "YYYY-MM-DD", the date format of K02 / K03.
String actualFailureDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// A station's assets for one date with any saved actual failures (K02).
class ActualFailures extends Equatable {
  final String station;

  /// "YYYY-MM-DD".
  final String date;

  /// First day of the period ending on [date]; null when the reply has none.
  final String? from;

  /// Days one entry covers (interval set by the Zonal Railway); 1 = daily.
  final int periodDays;
  final List<ActualFailureRow> rows;

  /// Null until the entry is saved once.
  final String? savedBy;
  final DateTime? savedAt;

  const ActualFailures({
    required this.station,
    required this.date,
    required this.rows,
    this.from,
    this.periodDays = 1,
    this.savedBy,
    this.savedAt,
  });

  @override
  List<Object?> get props => [station, date, from, periodDays, rows, savedBy, savedAt];
}

/// One asset in K02.
class ActualFailureRow extends Equatable {
  final String assetTypeName;
  final String assetNumber;
  final int failures;
  final String remarks;

  /// The RDPMS failure alert for that asset that day, or "---".
  final String alerted;

  const ActualFailureRow({
    required this.assetTypeName,
    required this.assetNumber,
    required this.failures,
    required this.remarks,
    required this.alerted,
  });

  @override
  List<Object?> get props => [assetTypeName, assetNumber, failures, remarks, alerted];
}
