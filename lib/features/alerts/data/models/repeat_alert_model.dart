import '../../../../core/utils/date_formats.dart';
import '../../../../core/utils/json_read.dart';
import '../../domain/entities/repeat_alert.dart';
import 'alert_model.dart';

/// D11 — one row of Repeat alerts (POST /alerts/repeats), most repeats first.
class RepeatAlertModel extends RepeatAlert {
  const RepeatAlertModel({
    required super.id,
    required super.zone,
    required super.division,
    required super.station,
    required super.alertType,
    required super.assetTypeName,
    required super.assetNumber,
    required super.incidence,
    required super.status,
    required super.feedbackAt,
    required super.responseMinutes,
    required super.repeats,
    required super.totalRepeats,
    required super.reachedLevel,
    required super.maintainerName,
  });

  factory RepeatAlertModel.fromJson(Map<String, dynamic> json) {
    final repeats = json['repeats'];
    return RepeatAlertModel(
      id: JsonRead.str(json['id']),
      zone: JsonRead.str(json['zone']),
      division: JsonRead.str(json['division']),
      station: JsonRead.str(json['station']),
      alertType: JsonRead.str(json['alertType']),
      assetTypeName: JsonRead.str(json['assetTypeName']),
      assetNumber: JsonRead.str(json['assetNumber']),
      incidence: DateFormats.parseApi(json['incidence']),
      status: JsonRead.str(json['status']),
      feedbackAt: DateFormats.parseApi(json['feedbackAt']),
      responseMinutes: JsonRead.integer(json['responseMinutes']),
      repeats: {
        for (final l in EscalationLevel.values)
          l: repeats is Map ? JsonRead.integer(repeats[l.code]) : 0,
      },
      totalRepeats: JsonRead.integer(json['totalRepeats']),
      reachedLevel: EscalationLevel.fromCode(
        JsonRead.strOrNull(json['reachedLevel']),
      ),
      maintainerName: JsonRead.strOrNull(json['maintainerName']),
    );
  }

  static List<RepeatAlertModel> listFromJson(Object? json) =>
      (json as List? ?? []).map((e) => RepeatAlertModel.fromJson(e)).toList();

  /// Mock repeats to the maintainer per alert id (Annex D §13.2 times).
  /// Alerts not listed needed no repeat.
  static const _mockRepeats = <String, int>{'A0991': 1, 'A0965': 1, 'A0975': 1};

  /// Mock highest level after [minutes] without feedback (Annex D §13.3
  /// indicative times); the real one comes from the server.
  static EscalationLevel _mockReached(int minutes) => switch (minutes) {
        < 30 => EscalationLevel.maintainer,
        < 60 => EscalationLevel.jeSe,
        < 120 => EscalationLevel.sse,
        _ => EscalationLevel.asteDste,
      };

  /// Mock reply, in the shape of the API document: the mock alerts of Alert
  /// Live and Alert History with their repeats.
  static List<RepeatAlertModel> mock() {
    final now = DateTime.now();
    final rows = [
      for (final a in [...AlertModel.mockLiveJson, ...AlertModel.mockHistoryJson])
        _mockRow(a, now),
    ];
    return listFromJson(rows)
      ..sort((a, b) => b.totalRepeats.compareTo(a.totalRepeats));
  }

  static Map<String, dynamic> _mockRow(Map<String, dynamic> a, DateTime now) {
    final incidence = DateFormats.parseApi(a['incidence']) ?? now;
    final feedbackAt = DateFormats.parseApi(a['feedbackAt']);
    final minutes = (feedbackAt ?? now).difference(incidence).inMinutes;
    final repeats = _mockRepeats[a['id']] ?? 0;
    return {
      'id': a['id'],
      'zone': a['zone'],
      'division': a['division'],
      'station': a['station'],
      'alertType': a['alertType'],
      'assetTypeName': a['assetTypeName'],
      'assetNumber': a['assetNumber'],
      'incidence': a['incidence'],
      'status': a['status'] ?? 'PENDING',
      'feedbackAt': a['feedbackAt'],
      'responseMinutes': minutes,
      'repeats': {
        for (final l in EscalationLevel.values) l.code: l == EscalationLevel.maintainer ? repeats : 0,
      },
      'totalRepeats': repeats,
      'reachedLevel': _mockReached(minutes).code,
      'maintainerName': a['maintainerName'],
    };
  }
}
