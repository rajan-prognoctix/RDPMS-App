import '../../../../core/network/search_filter_request.dart';
import '../../../../core/utils/date_formats.dart';
import '../../domain/entities/health_live.dart';
import 'health_mock_json.dart';

/// H01 — RDPMS Health Live (POST /health/live): totals and faulty items.
class HealthLiveModel extends HealthLive {
  const HealthLiveModel({required super.totals, required super.faults});

  factory HealthLiveModel.fromJson(Map<String, dynamic> json) {
    return HealthLiveModel(
      totals: HealthTotalsModel.fromJson(json['totals'] ?? {}),
      faults: (json['faults'] as List? ?? []).map((e) => HealthFaultModel.fromJson(e)).toList(),
    );
  }

  /// Mock reply for [request], in the same shape as the API document.
  factory HealthLiveModel.mock(SearchFilterRequest request) =>
      HealthLiveModel.fromJson(HealthMockJson.live(request));
}

/// Total and faulty sensors, IoTs, network and station gateways.
class HealthTotalsModel extends HealthTotals {
  const HealthTotalsModel({
    required super.sensors,
    required super.faultySensors,
    required super.iots,
    required super.faultyIots,
    required super.network,
    required super.faultyNetwork,
    required super.gateways,
    required super.faultyGateways,
  });

  factory HealthTotalsModel.fromJson(Map<String, dynamic> json) {
    return HealthTotalsModel(
      sensors: json['sensors'] ?? 0,
      faultySensors: json['faultySensors'] ?? 0,
      iots: json['iots'] ?? 0,
      faultyIots: json['faultyIots'] ?? 0,
      network: json['network'] ?? 0,
      faultyNetwork: json['faultyNetwork'] ?? 0,
      gateways: json['gateways'] ?? 0,
      faultyGateways: json['faultyGateways'] ?? 0,
    );
  }
}

/// One faulty item; only the faulty part is filled, the others are null.
class HealthFaultModel extends HealthFault {
  const HealthFaultModel({
    required super.zone,
    required super.division,
    required super.station,
    super.assetTypeName,
    super.assetNumber,
    super.faultySensor,
    super.faultyIot,
    super.faultyNetwork,
    super.faultyGateway,
    super.since,
  });

  factory HealthFaultModel.fromJson(Map<String, dynamic> json) {
    return HealthFaultModel(
      zone: json['zone'] ?? '',
      division: json['division'] ?? '',
      station: json['station'] ?? '',
      assetTypeName: json['assetTypeName'],
      assetNumber: json['assetNumber'],
      faultySensor: json['faultySensor'],
      faultyIot: json['faultyIot'],
      faultyNetwork: json['faultyNetwork'],
      faultyGateway: json['faultyGateway'],
      since: DateFormats.parseApi(json['since']),
    );
  }
}
