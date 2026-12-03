import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/station_health.dart';
import 'health_mock_json.dart';

/// H02 — Health pictorial (POST /health/pictorial): one entry per station.
class StationHealthModel extends StationHealth {
  const StationHealthModel({
    required super.station,
    required super.gatewayWorking,
    required super.networkWorking,
    required super.iots,
  });

  factory StationHealthModel.fromJson(Map<String, dynamic> json) {
    return StationHealthModel(
      station: json['station'] ?? '',
      gatewayWorking: json['gatewayWorking'] ?? false,
      networkWorking: json['networkWorking'] ?? false,
      iots: (json['iots'] as List? ?? []).map((e) => IotHealthModel.fromJson(e)).toList(),
    );
  }

  static List<StationHealthModel> listFromJson(Object? json) =>
      (json as List? ?? []).map((e) => StationHealthModel.fromJson(e)).toList();

  /// Mock reply for [request], in the same shape as the API document.
  static List<StationHealthModel> mockList(SearchFilterRequest request) =>
      listFromJson(HealthMockJson.pictorial(request));
}

/// One IoT with its sensors.
class IotHealthModel extends IotHealth {
  const IotHealthModel({
    required super.assetNumber,
    required super.assetTypeName,
    required super.working,
    required super.sensors,
  });

  factory IotHealthModel.fromJson(Map<String, dynamic> json) {
    return IotHealthModel(
      assetNumber: json['assetNumber'] ?? '',
      assetTypeName: json['assetTypeName'] ?? '',
      working: json['working'] ?? false,
      sensors: (json['sensors'] as List? ?? []).map((e) => SensorHealthModel.fromJson(e)).toList(),
    );
  }
}

/// One sensor of an IoT.
class SensorHealthModel extends SensorHealth {
  const SensorHealthModel({required super.name, required super.working});

  factory SensorHealthModel.fromJson(Map<String, dynamic> json) {
    return SensorHealthModel(name: json['name'] ?? '', working: json['working'] ?? false);
  }
}
