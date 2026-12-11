import '../../../../core/utils/json_read.dart';
 import '../../domain/entities/alert_live.dart';
import 'alert_model.dart';

/// D01 — Alert Live with counts (POST /alerts/live).
class AlertLiveModel extends AlertLive {
  const AlertLiveModel({required super.counts, required super.alerts});

  factory AlertLiveModel.fromJson(Map<String, dynamic> json) {
    return AlertLiveModel(
      counts: AlertCountsModel.fromJson(
        json['counts'] is Map<String, dynamic> ? json['counts'] : const {},
      ),
      alerts: [
        for (final e in json['alerts'] as List? ?? const [])
          if (e is Map<String, dynamic>) AlertModel.fromJson(e),
      ],
    );
  }

  /// Mock reply, in the same shape as the API document.
  factory AlertLiveModel.mock() {
    final alerts = AlertModel.mockLiveJson;
    final failure = alerts.where((a) => a['alertType'] == 'FAILURE').length;
    return AlertLiveModel.fromJson({
      'counts': {
        'predictive': alerts.length - failure,
        'failure': failure,
        'total': alerts.length,
      },
      'alerts': alerts,
    });
  }
}

/// Pending alert counts shown above the Alert Live list.
class AlertCountsModel extends AlertCounts {
  const AlertCountsModel({
    required super.predictive,
    required super.failure,
    required super.total,
  });

  factory AlertCountsModel.fromJson(Map<String, dynamic> json) {
    return AlertCountsModel(
      predictive: JsonRead.integer(json['predictive']),
      failure: JsonRead.integer(json['failure']),
      total: JsonRead.integer(json['total']),
    );
  }
}
