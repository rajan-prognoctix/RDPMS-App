import 'package:equatable/equatable.dart';

/// RDPMS Health Summary: % availability of sensors, IoTs, network and
/// gateways in a period. A combined field is "-----".
class HealthSummaryRow extends Equatable {
  final String zone;
  final String division;
  final String station;
  final String assetTypeName;
  final int sensors;
  final double sensorPct;
  final int iots;
  final double iotPct;
  final int network;
  final double networkPct;
  final int gateways;
  final double gatewayPct;

  const HealthSummaryRow({
    required this.zone,
    required this.division,
    required this.station,
    required this.assetTypeName,
    required this.sensors,
    required this.sensorPct,
    required this.iots,
    required this.iotPct,
    required this.network,
    required this.networkPct,
    required this.gateways,
    required this.gatewayPct,
  });

  @override
  List<Object?> get props => [
        zone,
        division,
        station,
        assetTypeName,
        sensors,
        sensorPct,
        iots,
        iotPct,
        network,
        networkPct,
        gateways,
        gatewayPct,
      ];
}
