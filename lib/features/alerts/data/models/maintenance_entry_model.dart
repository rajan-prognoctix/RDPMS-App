import '../../../../core/utils/date_formats.dart';
import '../../domain/entities/maintenance_entry.dart';

/// E01 / E02 — one asset in maintenance mode (MaintenanceEntry).
class MaintenanceEntryModel extends MaintenanceEntry {
  const MaintenanceEntryModel({
    required super.id,
    required super.zone,
    required super.division,
    required super.station,
    required super.assetTypeCode,
    required super.assetTypeName,
    required super.assetNumber,
    required super.from,
    required super.to,
    super.setBy,
  });

  factory MaintenanceEntryModel.fromJson(Map<String, dynamic> json) {
    return MaintenanceEntryModel(
      id: json['id'] ?? '',
      zone: json['zone'] ?? '',
      division: json['division'] ?? '',
      station: json['station'] ?? '',
      assetTypeCode: json['assetTypeCode'] ?? '',
      assetTypeName: json['assetTypeName'] ?? '',
      assetNumber: json['assetNumber'] ?? '',
      from: DateFormats.parseApi(json['from']) ?? DateTime.now(),
      to: DateFormats.parseApi(json['to']) ?? DateTime.now(),
      setBy: json['setBy'],
    );
  }

  static List<MaintenanceEntryModel> listFromJson(Object? json) =>
      (json as List? ?? []).map((e) => MaintenanceEntryModel.fromJson(e)).toList();

  // ---------------------------------------------------------------------------
  // Mock data (backend not deployed), in the shape of the API document.
  // ---------------------------------------------------------------------------

  /// Mock reply of E01: entries not yet ended, newest first.
  static List<MaintenanceEntryModel> mock() => listFromJson(mockJson)
      .where((m) => m.to.isAfter(DateTime.now()))
      .toList();

  /// Active entries. Activate / clear change this list while mocking.
  static final List<Map<String, dynamic>> mockJson = [
    {
      'id': 'MM-0001',
      'zone': 'NCR',
      'division': 'PYRJ',
      'station': 'PRYJ',
      'assetTypeCode': 'EOP',
      'assetTypeName': 'Point Machine',
      'assetNumber': 'PT-103',
      'from': DateFormats.api(DateTime.now().subtract(const Duration(minutes: 20))),
      'to': DateFormats.api(DateTime.now().add(const Duration(hours: 1))),
      'setBy': 'ESM Demo Maintainer',
    },
  ];
}
