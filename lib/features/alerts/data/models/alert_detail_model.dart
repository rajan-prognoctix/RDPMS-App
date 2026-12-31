 import '../../../../core/utils/date_formats.dart';
import '../../../../core/utils/json_read.dart';
import '../../domain/entities/alert_detail.dart';
import '../../domain/entities/repeat_alert.dart';
import '../../domain/entities/review_item.dart';
import 'alert_model.dart';
import 'review_item_model.dart';

/// D02 — Alert details (GET /alerts/{id}): the Alert plus the technical
/// information at the time of the alert (Annex D §1).
class AlertDetailModel extends AlertDetail {
  const AlertDetailModel({
    required super.alert,
    required super.parameters,
    required super.snapshot,
    required super.trace,
    required super.traceLabel,
    required super.trail,
    super.feedbackBy,
    super.remainingLifeDays,
    super.escalation,
    super.heldBack,
    super.reviewOpen,
  });

  factory AlertDetailModel.fromJson(Map<String, dynamic> json) {
    final snapshot = json['snapshot'] as Map<String, dynamic>? ?? {};
    return AlertDetailModel(
      alert: AlertModel.fromJson(json),
      parameters: (json['parameters'] as List? ?? [])
          .map((e) => AlertParameterModel.fromJson(e))
          .toList(),
      snapshot: {for (final e in snapshot.entries) if (e.value is num) e.key: e.value as num},
      trace: (json['trace'] as List? ?? [])
          .map((e) => TracePointModel.fromJson(e))
          .toList(),
      traceLabel: json['traceLabel']?.toString(),
      trail: (json['trail'] as List? ?? [])
          .map((e) => TrailEntryModel.fromJson(e))
          .toList(),
      feedbackBy: JsonRead.strOrNull(json['feedbackBy']),
      remainingLifeDays: _number(json['remainingLifeDays'])?.round(),
      escalation: [
        for (final e in _maps(json['escalation']))
          AlertEscalationStep(
            level: EscalationLevel.fromCode(JsonRead.strOrNull(e['level'])),
            sent: JsonRead.boolean(e['sent']),
            dueAt: DateFormats.parseApi(e['dueAt']),
            repeatsSent: JsonRead.integer(e['repeatsSent']),
            repeatHours: _number(e['repeatHours'])?.round(),
            nextAt: DateFormats.parseApi(e['nextAt']),
            recipients: [
              if (e['recipients'] is List)
                for (final r in e['recipients'] as List) JsonRead.str(r),
            ],
          ),
      ],
      heldBack: [
        for (final e in _maps(json['heldBack']))
          HeldBackAlert(
            at: DateFormats.parseApi(e['at']),
            alertType: JsonRead.str(e['alertType']),
            alertSource: JsonRead.strOrNull(e['alertSource']),
            causeCode: JsonRead.str(e['causeCode']),
            causeDetail: JsonRead.str(e['causeDetail']),
          ),
      ],
      reviewOpen: JsonRead.boolean(json['reviewOpen']),
    );
  }

  static Iterable<Map<String, dynamic>> _maps(Object? json) =>
      json is List ? json.whereType<Map<String, dynamic>>() : const [];

  /// Mock reply for alert [id], in the same shape as the API document.
  factory AlertDetailModel.mock(String id) {
    final alert = AlertModel.mockJsonById(id) ?? AlertModel.mockLiveJson.first;
    final assetType = alert['assetTypeCode'] as String;
    final params = _mockParameters[assetType] ?? _mockParameters['DEFAULT']!;
    final isPoint = assetType == 'EOP';
    return AlertDetailModel.fromJson({
      ...alert,
      'status': alert['status'] ?? 'PENDING',
      'feedback': alert['feedback'],
      'remarks': alert['remarks'],
      'parameters': [
        for (final p in params)
          {'code': p.$1, 'name': p.$2, 'unit': p.$3, 'min': p.$4, 'max': p.$5},
      ],
      'snapshot': {for (final p in params) p.$1: p.$6},
      'trace': isPoint
          ? [
              for (var i = 0; i < _mockCurrent.length; i++)
                {'t': i * 0.2, 'value': _mockCurrent[i]},
            ]
          : [],
      'traceLabel': isPoint ? 'Motor current during the operation (A)' : null,
      'trail': _mockTrail(alert),
      'escalation': _mockEscalation(alert),
      'reviewOpen': ReviewItemModel.mockJson.any(
        (r) => (r['alert'] as Map?)?['id'] == id && r['stage'] != ReviewStages.closed,
      ),
    });
  }

  /// Mock steps with the indicative first-push times of Annex D §13.3.
  static List<Map<String, dynamic>> _mockEscalation(Map<String, dynamic> alert) {
    final from = DateFormats.parseApi(alert['incidence']) ?? DateTime.now();
    final stop = DateFormats.parseApi(alert['feedbackAt']) ?? DateTime.now();
    const minutes = [0, 30, 60, 120, null];
    return [
      for (final l in EscalationLevel.values)
        {
          'level': l.code,
          'sent': minutes[l.index] != null &&
              !from.add(Duration(minutes: minutes[l.index]!)).isAfter(stop),
          'dueAt': minutes[l.index] == null
              ? null
              : DateFormats.api(from.add(Duration(minutes: minutes[l.index]!))),
          'repeatsSent': 0,
          'recipients': const <String>[],
        },
    ];
  }

  /// Mock trail built from the alert's own times.
  static List<Map<String, dynamic>> _mockTrail(Map<String, dynamic> alert) => [
        {
          'at': alert['incidence'],
          'text': '${alert['alertType'] == 'FAILURE' ? 'Failure' : 'Predictive'} alert raised '
              'and sent to maintainer, JE/SSE and divisional control',
        },
        if (alert['feedback'] != null)
          {
            'at': alert['feedbackAt'],
            'text': 'Feedback ${alert['feedback']} given by ${alert['maintainerName']}'
                '${alert['remarks'] == null ? '' : ': ${alert['remarks']}'}',
          },
        if (alert['rectification'] != null)
          {'at': alert['rectification'], 'text': 'Alert cleared'},
      ];

  /// Motor current samples (A) of a point machine operation.
  static const _mockCurrent = <double>[
    1, 1.2, 3.8, 5.2, 5.5, 5.6, 5.6, 5.7, 5.8, 5.8, 5.7, 5.8, 5.8, 5.7, 5.8,
    5.8, 5.7, 5.8, 5.8, 5.6, 5.7, 5.8, 5.8, 5.7, 5.8, 5.6, 4.0, 1.0, 0.3, 0.1,
  ];

  /// Asset type → (code, name, unit, min, max, value at the alert).
  static const _mockParameters = <String, List<(String, String, String, num?, num?, num)>>{
    'EOP': [
      ('VPT NWKR', '24 VDC at RR from Loc Normal', 'V', 21, 26, 23.8),
      ('NWKR', 'Digital status of NWKR', '', null, null, 1),
      ('RWKR', 'Digital status of RWKR', '', null, null, 0),
      ('VPT 110 DC LOC N', '110 DC at Loc box for Normal', 'V', 90, 120, 84.6),
      ('IPT N', 'Point machine current Normal', 'A', null, 5, 5.8),
      ('TPT N', 'Normal operation time', 's', null, 8, 9.2),
      ('TPT R', 'Reverse operation time', 's', null, 8, 4.1),
    ],
    'DCT': [
      ('VTC TFC O/P', 'Track feed charger O/P voltage', 'V', 9, 12, 9.8),
      ('TPR', 'Digital status of TPR', '', null, null, 1),
      ('ITC FEED END', 'Track feed current', 'mA', null, null, 505),
      ('ITC RELAY END', 'Track relay end current', 'mA', 210, null, 188),
      ('VTC TR', 'Track relay voltage (QTA2)', 'V', 2.1, null, 2.6),
      ('IBALST', 'Ballast / sleeper current', 'mA', null, 300, 317),
      ('RRAIL', 'Rail resistance', 'Ohm', null, null, 0.42),
    ],
    'LED': [
      ('HR', 'Digital status of HR', '', null, null, 1),
      ('HECR', 'Digital status of HECR', '', null, null, 0),
      ('VSIG HPR', 'HPR voltage', 'V', 21, null, 3.2),
      ('VSIG RG', 'Red aspect voltage', 'V', 90, null, 109),
      ('ISIG RG', 'Red aspect current', 'mA', 110, null, 128),
    ],
    'IPS': [
      ('VIPS I/P', 'IPS input voltage', 'V', 160, 270, 228),
      ('VIPS 110 DC', 'IPS 110 DC O/P voltage', 'V', 100, 125, 98.4),
      ('IIPS BATT CHAR 110 DC', 'Battery charging current', 'A', null, null, -3.2),
      ('VIPS DC R EXT', 'DC-DC relay external voltage', 'V', 21, 26, 24.2),
    ],
    'DEFAULT': [
      ('VEQ', 'Power supply of equipment', 'V', null, null, 24.0),
      ('IEQ', 'Current of equipment', 'A', null, null, 0.8),
    ],
  };
}

/// One parameter of the asset with its limits.
class AlertParameterModel extends AlertParameter {
  const AlertParameterModel({
    required super.code,
    required super.name,
    required super.unit,
    super.min,
    super.max,
  });

  factory AlertParameterModel.fromJson(Map<String, dynamic> json) {
    return AlertParameterModel(
      code: JsonRead.str(json['code']),
      name: JsonRead.str(json['name']),
      unit: JsonRead.str(json['unit']),
      min: _number(json['min']),
      max: _number(json['max']),
    );
  }
}

/// A limit as a number; null for "__", "*" or a missing value.
num? _number(Object? value) =>
    value is num ? value : num.tryParse(value?.toString() ?? '');

/// One sample of the current curve: [t] seconds from the start.
class TracePointModel extends TracePoint {
  const TracePointModel({required super.t, required super.value});

  factory TracePointModel.fromJson(Map<String, dynamic> json) {
    return TracePointModel(
      t: (_number(json['t']) ?? 0).toDouble(),
      value: (_number(json['value']) ?? 0).toDouble(),
    );
  }
}

/// One line of the alert trail.
class TrailEntryModel extends TrailEntry {
  const TrailEntryModel({required super.at, required super.text, super.by});

  factory TrailEntryModel.fromJson(Map<String, dynamic> json) {
    return TrailEntryModel(
      at: DateFormats.parseApi(json['at']),
      text: JsonRead.str(json['text']),
      by: JsonRead.strOrNull(json['by']),
    );
  }
}
