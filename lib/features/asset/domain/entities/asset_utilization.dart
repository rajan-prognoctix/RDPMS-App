import 'package:equatable/equatable.dart';

/// J02 — one Asset Utilization row: number of operations of one asset in the
/// period. The server sends most first.
class AssetUtilization extends Equatable {
  final String zone;
  final String division;
  final String station;
  final String assetTypeName;
  final String assetNumber;
  final int operations;

  const AssetUtilization({
    required this.zone,
    required this.division,
    required this.station,
    required this.assetTypeName,
    required this.assetNumber,
    required this.operations,
  });

  @override
  List<Object?> get props => [zone, division, station, assetTypeName, assetNumber, operations];
}
