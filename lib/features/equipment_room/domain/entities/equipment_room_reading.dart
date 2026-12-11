import 'package:equatable/equatable.dart';

/// I01 / I02 — one equipment room reading (live or history).
/// [doorOpen] only for relay rooms, else null.
class EquipmentRoomReading extends Equatable {
  final String zone;
  final String division;
  final String station;
  final String roomType;
  final String roomName;
  final double temperature;
  final double humidity;
  final bool? doorOpen;
  final DateTime? at;

  const EquipmentRoomReading({
    required this.zone,
    required this.division,
    required this.station,
    required this.roomType,
    required this.roomName,
    required this.temperature,
    required this.humidity,
    this.doorOpen,
    this.at,
  });

  @override
  List<Object?> get props => [
    zone,
    division,
    station,
    roomType,
    roomName,
    temperature,
    humidity,
    doorOpen,
    at,
  ];
}
