import 'package:equatable/equatable.dart';

/// J01 — one Asset Detail row: number of assets of one type and make.
/// A combined field comes back as "-----".
class AssetDetail extends Equatable {
  final String zone;
  final String division;
  final String station;
  final String assetTypeName;
  final String make;
  final int count;

  const AssetDetail({
    required this.zone,
    required this.division,
    required this.station,
    required this.assetTypeName,
    required this.make,
    required this.count,
  });

  @override
  List<Object?> get props => [zone, division, station, assetTypeName, make, count];
}
