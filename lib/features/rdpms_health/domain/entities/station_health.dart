import 'package:equatable/equatable.dart';

/// Health pictorial: one entry per station.
class StationHealth extends Equatable {
  final String station;
  final bool gatewayWorking;
  final bool networkWorking;
  final List<IotHealth> iots;

  const StationHealth({
    required this.station,
    required this.gatewayWorking,
    required this.networkWorking,
    required this.iots,
  });

  @override
  List<Object?> get props => [station, gatewayWorking, networkWorking, iots];
}

/// One IoT with its sensors.
class IotHealth extends Equatable {
  final String assetNumber;
  final String assetTypeName;
  final bool working;
  final List<SensorHealth> sensors;

  const IotHealth({
    required this.assetNumber,
    required this.assetTypeName,
    required this.working,
    required this.sensors,
  });

  @override
  List<Object?> get props => [assetNumber, assetTypeName, working, sensors];
}

/// One sensor of an IoT.
class SensorHealth extends Equatable {
  final String name;
  final bool working;

  const SensorHealth({required this.name, required this.working});

  @override
  List<Object?> get props => [name, working];
}
