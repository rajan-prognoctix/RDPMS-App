import 'package:equatable/equatable.dart';

/// RDPMS Health Live: totals and faulty items.
class HealthLive extends Equatable {
  final HealthTotals totals;
  final List<HealthFault> faults;

  const HealthLive({required this.totals, required this.faults});

  @override
  List<Object?> get props => [totals, faults];
}

/// Total and faulty sensors, IoTs, network and station gateways.
class HealthTotals extends Equatable {
  final int sensors;
  final int faultySensors;
  final int iots;
  final int faultyIots;
  final int network;
  final int faultyNetwork;
  final int gateways;
  final int faultyGateways;

  const HealthTotals({
    required this.sensors,
    required this.faultySensors,
    required this.iots,
    required this.faultyIots,
    required this.network,
    required this.faultyNetwork,
    required this.gateways,
    required this.faultyGateways,
  });

  @override
  List<Object?> get props =>
      [sensors, faultySensors, iots, faultyIots, network, faultyNetwork, gateways, faultyGateways];
}

/// One faulty item; only the faulty part is filled, the others are null.
class HealthFault extends Equatable {
  final String zone;
  final String division;
  final String station;
  final String? assetTypeName;
  final String? assetNumber;
  final String? faultySensor;
  final String? faultyIot;
  final String? faultyNetwork;
  final String? faultyGateway;
  final DateTime? since;

  const HealthFault({
    required this.zone,
    required this.division,
    required this.station,
    this.assetTypeName,
    this.assetNumber,
    this.faultySensor,
    this.faultyIot,
    this.faultyNetwork,
    this.faultyGateway,
    this.since,
  });

  @override
  List<Object?> get props => [
        zone,
        division,
        station,
        assetTypeName,
        assetNumber,
        faultySensor,
        faultyIot,
        faultyNetwork,
        faultyGateway,
        since,
      ];
}
