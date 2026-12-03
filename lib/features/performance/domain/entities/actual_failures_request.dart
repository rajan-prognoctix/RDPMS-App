import 'package:equatable/equatable.dart';

/// K03 — save a station's actual failures for one date. Saving again for the
/// same station and date replaces the entry.
class ActualFailuresRequest extends Equatable {
  final String station;

  /// "YYYY-MM-DD"; never a future date.
  final String date;
  final List<ActualFailureEntry> rows;

  const ActualFailuresRequest({
    required this.station,
    required this.date,
    required this.rows,
  });

  @override
  List<Object?> get props => [station, date, rows];
}

/// Failures entered for one asset: whole number ≥ 0, plus remarks.
class ActualFailureEntry extends Equatable {
  final String assetNumber;
  final int failures;
  final String remarks;

  const ActualFailureEntry({
    required this.assetNumber,
    required this.failures,
    required this.remarks,
  });

  @override
  List<Object?> get props => [assetNumber, failures, remarks];
}
