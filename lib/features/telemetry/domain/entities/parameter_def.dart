import 'package:equatable/equatable.dart';

import '../../../../core/mock/mock_models.dart';

/// One parameter of an asset type: code, name, unit and limits.
///
/// The spec (Annex A p.43) has three limits — Max safe, Min safe, Min fail.
class ParameterDef extends Equatable {
  final String code;
  final String name;
  final String unit;

  /// Min safe.
  final String? min;

  /// Max safe.
  final String? max;

  /// Min fail (Annex A p.43).
  final String? minFail;

  /// Annex A `para_id`.
  final String? paraId;

  const ParameterDef({
    required this.code,
    required this.name,
    required this.unit,
    this.min,
    this.max,
    this.minFail,
    this.paraId,
  });

  double? get minValue => double.tryParse(min ?? '');
  double? get maxValue => double.tryParse(max ?? '');
  double? get minFailValue => double.tryParse(minFail ?? '');

  /// Status of [value] against the limits: below Min fail = failure,
  /// outside Min safe … Max safe = predictive. Text values are healthy.
  AssetStatus statusOf(String value) {
    final v = double.tryParse(value);
    if (v == null) return AssetStatus.healthy;
    if (minFailValue != null && v < minFailValue!) return AssetStatus.failure;
    if (minValue != null && v < minValue!) return AssetStatus.predictive;
    if (maxValue != null && v > maxValue!) return AssetStatus.predictive;
    return AssetStatus.healthy;
  }

  @override
  List<Object?> get props => [code, name, unit, min, max, minFail, paraId];
}
