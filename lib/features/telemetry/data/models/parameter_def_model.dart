import '../../domain/entities/parameter_def.dart';
import 'telemetry_mock_json.dart';

/// One parameter of an asset type: code, name, unit and limits (G01, G02, G03).
///
/// The API document sends only `min` / `max`. The spec (Annex A p.43) has
/// three limits — Max safe, Min safe, Min fail — so `minFail` is read too
/// when the server sends it. `minFail` and `paraId` are not in the API
/// document yet.
class ParameterDefModel extends ParameterDef {
  const ParameterDefModel({
    required super.code,
    required super.name,
    required super.unit,
    super.min,
    super.max,
    super.minFail,
    super.paraId,
  });

  factory ParameterDefModel.fromJson(Map<String, dynamic> json) {
    return ParameterDefModel(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      unit: json['unit'] ?? '',
      min: _textOrNull(json['min']),
      max: _textOrNull(json['max']),
      minFail: _textOrNull(json['minFail']),
      paraId: _textOrNull(json['paraId']),
    );
  }

  static List<ParameterDefModel> listFromJson(Object? json) =>
      (json as List? ?? []).map((e) => ParameterDefModel.fromJson(e)).toList();

  /// G03 mock reply for [assetType], in the same shape as the API document.
  static List<ParameterDefModel> mockList(String assetType) =>
      listFromJson(TelemetryMockJson.parametersFor(assetType));
}

/// A number or text from the API as display text; null when missing.
String? _textOrNull(Object? value) => value?.toString();
