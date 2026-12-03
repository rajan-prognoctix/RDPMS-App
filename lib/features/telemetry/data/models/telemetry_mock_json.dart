/// Mock telemetry in the API document's JSON shape (G01, G02, G03), used
/// while the backend is not deployed.
///
/// Codes follow Annex A exactly (no space after the V/I/T/R prefix).
/// `paraId` and `minFail` are not in the API document yet — see the
/// parameter model.
class TelemetryMockJson {
  TelemetryMockJson._();

  /// G03 reply per asset type.
  static List<Map<String, dynamic>> parametersFor(String assetType) =>
      _parameters[assetType] ?? _parameters['default']!;

  /// Latest values per asset type (G01 `values`).
  static Map<String, dynamic> valuesFor(String assetType) =>
      _values[assetType] ?? _values['default']!;

  static const _parameters = <String, List<Map<String, dynamic>>>{
    'EOP': [
      {'code': 'VPT NWKR', 'name': '24 VDC at RR from Loc Normal', 'unit': 'V', 'min': 21, 'minFail': 18, 'paraId': '00012000'},
      {'code': 'NWKR', 'name': 'Digital status of NWKR', 'unit': '', 'paraId': '00014010'},
      {'code': 'RWKR', 'name': 'Digital status of RWKR', 'unit': '', 'paraId': '00014011'},
      {'code': 'VPT 110 DC LOC N', 'name': '110 DC at Loc box for Normal', 'unit': 'V', 'min': 90, 'minFail': 82, 'paraId': '00012020'},
      {'code': 'IPT N', 'name': 'Point machine current Normal', 'unit': 'A', 'paraId': '00010030'},
      {'code': 'VPT 24 DC LOC N', 'name': '24 V DC to RR after detection (N)', 'unit': 'V', 'paraId': '00012040'},
      {'code': 'TPT N', 'name': 'Normal operation time', 'unit': 's', 'max': 8, 'paraId': '00019060'},
      {'code': 'TPT R', 'name': 'Reverse operation time', 'unit': 's', 'max': 8, 'paraId': '00019061'},
    ],
    'DCT': [
      {'code': 'VTC 24 DC TPR I/P', 'name': '24 V DC TPR I/P', 'unit': 'V', 'min': 21, 'minFail': 18, 'paraId': '20012000'},
      {'code': 'TPR', 'name': 'Digital status of TPR', 'unit': '', 'paraId': '20014010'},
      {'code': 'VTC TFC O/P', 'name': 'Track feed charger O/P voltage', 'unit': 'V', 'paraId': '20012021'},
      {'code': 'ITC FEED END', 'name': 'Track feed current', 'unit': 'mA', 'paraId': '20010125'},
      {'code': 'ITC RELAY END', 'name': 'Track relay end current', 'unit': 'mA', 'min': 210, 'minFail': 100, 'paraId': '20010141'},
      {'code': 'VTC TR', 'name': 'Track relay voltage (QTA2)', 'unit': 'V', 'max': 4.2, 'min': 2.1, 'paraId': '20012042'},
      {'code': 'IBALST', 'name': 'Ballast / sleeper current', 'unit': 'mA', 'paraId': '20010160'},
      {'code': 'RRAIL', 'name': 'Rail resistance', 'unit': 'Ω', 'paraId': '20018061'},
    ],
    'LED': [
      {'code': 'HR', 'name': 'Digital status of HR', 'unit': '', 'paraId': '10014011'},
      {'code': 'HECR', 'name': 'Digital status of HECR', 'unit': '', 'paraId': '10014000'},
      {'code': 'VSIG HPR', 'name': 'HPR voltage', 'unit': 'V', 'min': 21, 'minFail': 18, 'paraId': '10012021'},
      {'code': 'VSIG RG', 'name': 'Red aspect voltage', 'unit': 'V', 'min': 90, 'minFail': 82, 'paraId': '10013033'},
      {'code': 'ISIG RG', 'name': 'Red aspect current', 'unit': 'mA', 'max': 150, 'min': 110, 'minFail': 90, 'paraId': '10011143'},
    ],
    'IPS': [
      {'code': 'VIPS I/P', 'name': 'IPS input voltage', 'unit': 'V', 'paraId': '50003079'},
      {'code': 'VIPS 110 DC', 'name': 'IPS 110 DC O/P voltage', 'unit': 'V', 'paraId': '50002000'},
      {'code': 'IIPS BATT CHAR 110 DC', 'name': 'Battery charging current', 'unit': 'A', 'paraId': '50000078'},
      {'code': 'VIPS SIG-1 110 AC', 'name': 'Signal-1 O/P voltage', 'unit': 'V', 'paraId': '50003010'},
      {'code': 'VIPS DC R EXT', 'name': 'DC-DC relay external voltage', 'unit': 'V', 'paraId': '50002048'},
    ],
    'default': [
      {'code': 'VEQ', 'name': 'Power supply of equipment', 'unit': 'V'},
      {'code': 'IEQ', 'name': 'Current of equipment', 'unit': 'A'},
    ],
  };

  static const _values = <String, Map<String, dynamic>>{
    'EOP': {
      'VPT NWKR': 23.8, 'NWKR': 'UP', 'RWKR': 'DN', 'VPT 110 DC LOC N': 84.6,
      'IPT N': 1.62, 'VPT 24 DC LOC N': 24.1, 'TPT N': 9.2, 'TPT R': 4.1,
    },
    'DCT': {
      'VTC 24 DC TPR I/P': 23.6, 'TPR': 'UP', 'VTC TFC O/P': 9.8, 'ITC FEED END': 505,
      'ITC RELAY END': 188, 'VTC TR': 2.6, 'IBALST': 317, 'RRAIL': 0.42,
    },
    'LED': {'HR': 'UP', 'HECR': 'DN', 'VSIG HPR': 3.2, 'VSIG RG': 109, 'ISIG RG': 128},
    'IPS': {
      'VIPS I/P': 228, 'VIPS 110 DC': 98.4, 'IIPS BATT CHAR 110 DC': -3.2,
      'VIPS SIG-1 110 AC': 110.6, 'VIPS DC R EXT': 24.2,
    },
    'default': {'VEQ': 24.0, 'IEQ': 0.8},
  };
}
