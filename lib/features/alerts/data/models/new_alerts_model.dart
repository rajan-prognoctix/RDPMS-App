import '../../../../core/utils/date_formats.dart';
import '../../domain/entities/new_alerts.dart';
import 'alert_model.dart';

/// F02 — `{ "alerts": [ Alert… ], "serverTime": "…" }` (GET /alerts/new).
class NewAlertsModel extends NewAlerts {
  const NewAlertsModel({required super.alerts, super.serverTime});

  factory NewAlertsModel.fromJson(Map<String, dynamic> json) {
    return NewAlertsModel(
      alerts: [
        for (final e in json['alerts'] as List? ?? const [])
          if (e is Map<String, dynamic>) AlertModel.fromJson(e),
      ],
      serverTime: DateFormats.parseApi(json['serverTime']),
    );
  }

  /// Mock reply: pending mock alerts raised after [since].
  factory NewAlertsModel.mock(DateTime since) {
    return NewAlertsModel.fromJson({
      'alerts': [
        for (final json in AlertModel.mockLiveJson)
          if (DateFormats.parseApi(json['incidence'])?.isAfter(since) ?? false)
            json,
      ],
      'serverTime': DateFormats.api(DateTime.now()),
    });
  }
}
