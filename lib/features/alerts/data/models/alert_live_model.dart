import '../../domain/entities/alert_live.dart';
import 'alert_model.dart';

/// D01 — Alert Live with counts (POST /alerts/live).
class AlertLiveModel extends AlertLive {
  const AlertLiveModel({required super.counts, required super.alerts});

  factory AlertLiveModel.fromJson(Map<String, dynamic> json) {
    return AlertLiveModel(
      counts: AlertCountsModel.fromJson(json['counts'] ?? {}),
      alerts: (json['alerts'] as List? ?? [])
          .map((e) => AlertModel.fromJson(e))
          .toList(),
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
      predictive: json['predictive'] ?? 0,
      failure: json['failure'] ?? 0,
      total: json['total'] ?? 0,
    );
  }
}
