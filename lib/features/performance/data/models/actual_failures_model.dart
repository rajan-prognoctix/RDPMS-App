import '../../../../core/utils/date_formats.dart';
import '../../../../core/utils/json_read.dart';
import '../../domain/entities/actual_failures.dart';

/// K02 — a station's assets for one date with any saved actual failures
/// (GET /performance/actual-failures?station=&date=).
class ActualFailuresModel extends ActualFailures {
  const ActualFailuresModel({
    required super.station,
    required super.date,
    required super.rows,
    super.from,
    super.periodDays,
    super.savedBy,
    super.savedAt,
  });

  factory ActualFailuresModel.fromJson(Map<String, dynamic> json) {
    return ActualFailuresModel(
      station: json['station'] ?? '',
      date: json['date'] ?? '',
      rows: (json['rows'] as List? ?? [])
          .map((e) => ActualFailureRowModel.fromJson(e))
          .toList(),
      from: JsonRead.strOrNull(json['from']),
      periodDays: JsonRead.integer(json['periodDays'], fallback: 1),
      savedBy: json['savedBy'],
      savedAt: DateFormats.parseApi(json['savedAt']),
    );
  }

  /// Mock reply, in the same shape as the API document (assets of PRYJ).
  factory ActualFailuresModel.mock({required String station, required String date}) =>
      ActualFailuresModel.fromJson({
        'station': station,
        'date': date,
        'rows': const [
          {'assetTypeName': 'Point Machine', 'assetNumber': 'PT-101', 'failures': 1, 'remarks': 'Obstruction', 'alerted': 'PT-101 FAILURE 09:42'},
          {'assetTypeName': 'Point Machine', 'assetNumber': 'PT-102', 'failures': 0, 'remarks': '', 'alerted': '---'},
          {'assetTypeName': 'Point Machine', 'assetNumber': 'PT-103', 'failures': 0, 'remarks': '', 'alerted': '---'},
          {'assetTypeName': 'DC Track Circuit', 'assetNumber': 'TC-12', 'failures': 0, 'remarks': '', 'alerted': '---'},
          {'assetTypeName': 'DC Track Circuit', 'assetNumber': 'TC-101', 'failures': 0, 'remarks': '', 'alerted': '---'},
          {'assetTypeName': 'Main Signal', 'assetNumber': 'S-1', 'failures': 0, 'remarks': '', 'alerted': '---'},
          {'assetTypeName': 'Calling On Signal', 'assetNumber': 'CO-1', 'failures': 0, 'remarks': '', 'alerted': '---'},
          {'assetTypeName': 'Integrated Power Supply', 'assetNumber': 'IPS-1', 'failures': 0, 'remarks': '', 'alerted': '---'},
        ],
        'savedBy': null,
        'savedAt': null,
      });
}

/// One asset in K02.
class ActualFailureRowModel extends ActualFailureRow {
  const ActualFailureRowModel({
    required super.assetTypeName,
    required super.assetNumber,
    required super.failures,
    required super.remarks,
    required super.alerted,
  });

  factory ActualFailureRowModel.fromJson(Map<String, dynamic> json) {
    return ActualFailureRowModel(
      assetTypeName: json['assetTypeName'] ?? '',
      assetNumber: json['assetNumber'] ?? '',
      failures: json['failures'] ?? 0,
      remarks: json['remarks'] ?? '',
      alerted: json['alerted'] ?? '---',
    );
  }
}
