import 'dart:math' as math;

import '../../../../core/mock/mock_data.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/utils/date_formats.dart';
import '../../domain/entities/equipment_room_reading.dart';

/// I01 / I02 — one equipment room reading (POST /equipment-room/live,
/// /equipment-room/history). [doorOpen] only for relay rooms, else null.
class EquipmentRoomReadingModel extends EquipmentRoomReading {
  const EquipmentRoomReadingModel({
    required super.zone,
    required super.division,
    required super.station,
    required super.roomType,
    required super.roomName,
    required super.temperature,
    required super.humidity,
    super.doorOpen,
    super.at,
  });

  factory EquipmentRoomReadingModel.fromJson(Map<String, dynamic> json) {
    return EquipmentRoomReadingModel(
      zone: json['zone'] ?? '',
      division: json['division'] ?? '',
      station: json['station'] ?? '',
      roomType: json['roomType'] ?? '',
      roomName: json['roomName'] ?? '',
      temperature: (json['temperature'] as num? ?? 0).toDouble(),
      humidity: (json['humidity'] as num? ?? 0).toDouble(),
      doorOpen: json['doorOpen'],
      at: DateFormats.parseApi(json['at']),
    );
  }

  static List<EquipmentRoomReadingModel> listFromJson(Object? json) =>
      (json as List? ?? [])
          .map((e) => EquipmentRoomReadingModel.fromJson(e))
          .toList();

  /// I01 mock reply for [request], in the same shape as the API document.
  static List<EquipmentRoomReadingModel> mockLive(SearchFilterRequest request) {
    final now = DateFormats.api(DateTime.now());
    return listFromJson([
      for (final room in _mockRooms)
        if (_inFilter(request, room)) {...room, 'at': now},
    ]);
  }

  /// I02 mock reply for [request]: one reading every 30 min from To back to
  /// From (at most 96), newest first, in the same shape as the API document.
  static List<EquipmentRoomReadingModel> mockHistory(
    SearchFilterRequest request,
  ) {
    final to = request.to ?? DateTime.now();
    final from = request.from ?? to.subtract(const Duration(days: 1));
    final count = math.min(96, to.difference(from).inMinutes ~/ 30 + 1);
    final random = math.Random(42);
    double vary(num base, double spread) => double.parse(
      (base * (1 + (random.nextDouble() - 0.5) * spread)).toStringAsFixed(1),
    );

    final rooms = _mockRooms.where((r) => _inFilter(request, r));
    return listFromJson([
      for (final room in rooms)
        for (var i = 0; i < count; i++)
          {
            ...room,
            'temperature': vary(room['temperature'], 0.12),
            'humidity': vary(room['humidity'], 0.1),
            'doorOpen': room['doorOpen'] == null ? null : i == 3,
            'at': DateFormats.api(to.subtract(Duration(minutes: 30 * i))),
          },
    ]);
  }

  /// Latest readings, moved from the earlier `MockData.equipmentRooms`.
  static final _mockRooms = <Map<String, dynamic>>[
    _room('PRYJ', 'RR', 27.4, 52, false),
    _room('PRYJ', 'IPS', 31.2, 48),
    _room('PRYJ', 'BATT', 33.8, 61),
    _room('PRYJ', 'LOC', 39.5, 44),
    _room('PRYJ', 'OUTDOOR', 36.1, 40),
    _room('MJA', 'RR', 28.9, 57, true),
    _room('MJA', 'IPS', 32.0, 50),
    _room('LKO', 'RR', 26.2, 49, false),
  ];

  static Map<String, dynamic> _room(
    String station,
    String roomType,
    double temp,
    double humidity, [
    bool? doorOpen,
  ]) {
    final asset = MockData.assets.firstWhere((a) => a.sc == station);
    return {
      'zone': asset.zc,
      'division': asset.dc,
      'station': station,
      'roomType': roomType,
      'roomName': MockData.roomTypeNames[roomType] ?? roomType,
      'temperature': temp,
      'humidity': humidity,
      'doorOpen': doorOpen,
    };
  }

  /// Mock stand-in for the server's filter (empty list = all).
  static bool _inFilter(SearchFilterRequest request, Map<String, dynamic> row) {
    bool ok(List<String> values, Object? v) =>
        values.isEmpty || values.contains(v);
    return ok(request.zone, row['zone']) &&
        ok(request.division, row['division']) &&
        ok(request.station, row['station']) &&
        ok(request.roomType, row['roomType']);
  }
}
