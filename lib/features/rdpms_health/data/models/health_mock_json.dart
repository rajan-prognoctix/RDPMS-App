import '../../../../core/mock/mock_data.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/utils/date_formats.dart';

/// Mock RDPMS health replies in the API document's JSON shape (H01, H02,
/// H03), used while the backend is not deployed. Values come from the
/// earlier `MockData` health lists.
class HealthMockJson {
  HealthMockJson._();

  /// H01 reply.
  static Map<String, dynamic> live(SearchFilterRequest request) {
    final since = DateFormats.api(DateTime.now().subtract(const Duration(hours: 3)));
    return {
      'totals': {
        'sensors': 500, 'faultySensors': 20,
        'iots': 50, 'faultyIots': 2,
        'network': 50, 'faultyNetwork': 2,
        'gateways': 2, 'faultyGateways': 1,
      },
      'faults': [
        _fault('PRYJ', 'EOP', 'PT-101', since, sensor: 'IPT R (current sensor)'),
        _fault('PRYJ', 'DCT', 'TC-12', since, iot: 'IoT LB-3 (TC-12)'),
        _fault('MJA', 'ELC', 'LC-41', since, network: '4G link LC-41 gate hut'),
        _fault('MJA', null, null, since, gateway: 'Station Gateway 01'),
      ].where((f) => inFilter(request, f)).toList(),
    };
  }

  /// H02 reply (zone / division are extra, used only by the mock filter).
  static List<Map<String, dynamic>> pictorial(SearchFilterRequest request) => [
        {
          'zone': 'NCR', 'division': 'PYRJ', 'station': 'PRYJ',
          'gatewayWorking': true, 'networkWorking': true,
          'iots': [
            _iot('PT-101', 'EOP', true, 8, 0),
            _iot('PT-102', 'EOP', true, 6, 1),
            _iot('TC-12', 'DCT', false, 9, 9),
            _iot('S-1', 'LED', true, 12, 0),
          ],
        },
        {
          'zone': 'NCR', 'division': 'PYRJ', 'station': 'MJA',
          'gatewayWorking': false, 'networkWorking': false,
          'iots': [
            _iot('PT-201', 'EOP', true, 6, 0),
            _iot('LC-41', 'ELC', true, 5, 0),
          ],
        },
      ].where((s) => inFilter(request, s)).toList();

  /// H03 reply.
  static List<Map<String, dynamic>> summary(SearchFilterRequest request) => [
        _summary('PRYJ', 'EOP', 24, 98.6, 6, 99.2, 6, 99.8, 1, 100),
        _summary('PRYJ', 'DCT', 36, 97.4, 8, 96.1, 8, 99.5, 1, 100),
        _summary('MJA', 'EOP', 16, 99.9, 4, 100, 4, 100, 1, 92.3),
        _summary('LKO', 'EOP', 40, 99.1, 10, 99.7, 10, 98.9, 1, 100),
      ].where((r) => inFilter(request, r)).toList();

  static Map<String, dynamic> _fault(
    String station,
    String? assetType,
    String? assetNumber,
    String since, {
    String? sensor,
    String? iot,
    String? network,
    String? gateway,
  }) =>
      {
        ..._place(station),
        'assetTypeName': assetType == null ? null : MockData.assetTypeName(assetType),
        'assetNumber': assetNumber,
        'faultySensor': sensor,
        'faultyIot': iot,
        'faultyNetwork': network,
        'faultyGateway': gateway,
        'since': since,
      };

  static Map<String, dynamic> _iot(String assetNumber, String assetType, bool working, int sensors, int faulty) => {
        'assetNumber': assetNumber,
        'assetTypeName': MockData.assetTypeName(assetType),
        'working': working,
        'sensors': [
          for (var i = 1; i <= sensors; i++) {'name': 'Sensor $i', 'working': i <= sensors - faulty},
        ],
      };

  static Map<String, dynamic> _summary(
    String station,
    String assetType,
    int sensors,
    double sensorPct,
    int iots,
    double iotPct,
    int network,
    double networkPct,
    int gateways,
    double gatewayPct,
  ) =>
      {
        ..._place(station),
        'assetTypeName': MockData.assetTypeName(assetType),
        'sensors': sensors, 'sensorPct': sensorPct,
        'iots': iots, 'iotPct': iotPct,
        'network': network, 'networkPct': networkPct,
        'gateways': gateways, 'gatewayPct': gatewayPct,
      };

  /// Zone and division of a mock station.
  static Map<String, String> _place(String station) {
    final asset = MockData.assets.firstWhere((a) => a.sc == station);
    return {'zone': asset.zc, 'division': asset.dc, 'station': station};
  }
}

/// Mock stand-in for the server's filter: true when [row] is inside the
/// zone / division / station lists of [request] (empty list = all).
bool inFilter(SearchFilterRequest request, Map<String, dynamic> row) {
  bool ok(List<String> values, Object? v) => values.isEmpty || values.contains(v);
  return ok(request.zone, row['zone']) &&
      ok(request.division, row['division']) &&
      ok(request.station, row['station']);
}
