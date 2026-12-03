import 'package:equatable/equatable.dart';

/// E01 / E02 — one asset in maintenance mode (MaintenanceEntry).
class MaintenanceEntry extends Equatable {
  final String id;
  final String zone;
  final String division;
  final String station;
  final String assetTypeCode;
  final String assetTypeName;
  final String assetNumber;
  final DateTime from;
  final DateTime to;
  final String? setBy;

  const MaintenanceEntry({
    required this.id,
    required this.zone,
    required this.division,
    required this.station,
    required this.assetTypeCode,
    required this.assetTypeName,
    required this.assetNumber,
    required this.from,
    required this.to,
    this.setBy,
  });

  @override
  List<Object?> get props =>
      [id, zone, division, station, assetTypeCode, assetTypeName, assetNumber, from, to, setBy];
}
