import '../../domain/entities/actual_failures_request.dart';

/// K03 — save a station's actual failures for one date
/// (POST /performance/actual-failures, reply 204). Saving again for the same
/// station and date replaces the entry.
class ActualFailuresRequestModel extends ActualFailuresRequest {
  const ActualFailuresRequestModel({
    required super.station,
    required super.date,
    required super.rows,
  });

  factory ActualFailuresRequestModel.fromEntity(ActualFailuresRequest request) =>
      ActualFailuresRequestModel(
        station: request.station,
        date: request.date,
        rows: request.rows.map(ActualFailureEntryModel.fromEntity).toList(),
      );

  Map<String, dynamic> toJson() => {
        'station': station,
        'date': date,
        'rows': rows.map((r) => ActualFailureEntryModel.fromEntity(r).toJson()).toList(),
      };
}

/// Failures entered for one asset: whole number ≥ 0, plus remarks.
class ActualFailureEntryModel extends ActualFailureEntry {
  const ActualFailureEntryModel({
    required super.assetNumber,
    required super.failures,
    required super.remarks,
  });

  factory ActualFailureEntryModel.fromEntity(ActualFailureEntry entry) =>
      entry is ActualFailureEntryModel
          ? entry
          : ActualFailureEntryModel(
              assetNumber: entry.assetNumber,
              failures: entry.failures,
              remarks: entry.remarks,
            );

  Map<String, dynamic> toJson() => {
        'assetNumber': assetNumber,
        'failures': failures,
        'remarks': remarks,
      };
}
