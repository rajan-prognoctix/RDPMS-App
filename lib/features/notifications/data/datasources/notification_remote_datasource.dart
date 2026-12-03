import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/mock_api.dart';
import '../../../../core/utils/date_formats.dart';
import '../models/new_alerts_model.dart';
import '../models/notification_model.dart';

abstract class NotificationRemoteDataSource {
  /// F03 — new alerts, repeat alerts, escalations and maintenance reminders
  /// raised after [since] (all when null).
  Future<List<NotificationModel>> getNotifications({DateTime? since});

  /// F02 — alerts raised after [since] (fallback and catch-up for push).
  Future<NewAlertsModel> getNewAlerts({required DateTime since});
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final ApiClient client;
  NotificationRemoteDataSourceImpl(this.client);

  @override
  Future<List<NotificationModel>> getNotifications({DateTime? since}) => callApi(
        api: () async {
          final data = await client.get(
            ApiEndpoints.notifications,
            query: {if (since != null) 'since': DateFormats.api(since)},
          );
          return (data as List).map((e) => NotificationModel.fromJson(e)).toList();
        },
        mock: NotificationModel.mockList,
      );

  @override
  Future<NewAlertsModel> getNewAlerts({required DateTime since}) => callApi(
        api: () async {
          final data = await client.get(
            ApiEndpoints.alertsNew,
            query: {'since': DateFormats.api(since)},
          );
          return NewAlertsModel.fromJson(data as Map<String, dynamic>);
        },
        mock: () => NewAlertsModel.mock(since: since),
      );
}
