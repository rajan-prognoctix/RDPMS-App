import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/mock_api.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/utils/date_formats.dart';
import '../models/alert_detail_model.dart';
import '../models/alert_live_model.dart';
import '../models/alert_model.dart';
import '../models/alert_request_models.dart';
import '../models/alert_summary_row_model.dart';
import '../models/new_alerts_model.dart';
import '../../domain/entities/review_item.dart';
import '../models/repeat_alert_model.dart';
import '../models/review_item_model.dart';

/// D01–D09: alerts, feedback and PT / F review; D11 repeat alerts; F02 new alerts.
abstract class AlertsRemoteDataSource {
  Future<AlertLiveModel> getLiveAlerts(SearchFilterRequest request);
  Future<AlertDetailModel> getAlertDetail(String id);
  Future<void> acknowledge(String id);
  Future<void> giveFeedback(String id, FeedbackRequestModel request);
  Future<List<AlertModel>> getHistory(SearchFilterRequest request);
  Future<List<AlertSummaryRowModel>> getSummary(SearchFilterRequest request);
  Future<List<ReviewItemModel>> getReviews(String stage);
  Future<void> giveVendorRemark(String id, VendorRemarkRequestModel request);
  Future<void> giveReview(String id, ReviewRequestModel request);

  /// D10 — JE/SSE change of the feedback or remarks of a cleared alert.
  Future<void> changeFeedback(String id, ReviewRequestModel request);

  /// D11 — alerts of the period with their repeats per level.
  Future<List<RepeatAlertModel>> getRepeatAlerts(SearchFilterRequest request);

  /// F02 — alerts raised after [since].
  Future<NewAlertsModel> getNewAlerts(DateTime since);
}

class AlertsRemoteDataSourceImpl implements AlertsRemoteDataSource {
  final ApiClient client;
  AlertsRemoteDataSourceImpl(this.client);

  @override
  Future<AlertLiveModel> getLiveAlerts(SearchFilterRequest request) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.alertsLive, data: {
            // D01 answers 400 without `alert_type`.
            'alert_type': const ['ALL'],
            ...request.toJson(),
          });
          return AlertLiveModel.fromJson(data);
        },
        mock: AlertLiveModel.mock,
      );

  @override
  Future<AlertDetailModel> getAlertDetail(String id) => callApi(
        api: () async {
          final data = await client.get(ApiEndpoints.alertDetail(id));
          // The reply's `id` is a display id (e.g. "AL-20261210-000188");
          // Ack and feedback need the list id the page was opened with.
          return AlertDetailModel.fromJson({...data, 'id': id});
        },
        mock: () => AlertDetailModel.mock(id),
      );

  @override
  Future<NewAlertsModel> getNewAlerts(DateTime since) => callApi(
        api: () async {
          final data = await client.get(
            ApiEndpoints.newAlerts,
            query: {'since': DateFormats.api(since)},
          );
          return NewAlertsModel.fromJson(data);
        },
        mock: () => NewAlertsModel.mock(since),
      );

  @override
  Future<void> acknowledge(String id) => callApi(
        api: () => client.post(ApiEndpoints.alertAck(id)),
        mock: () => _MockActions.acknowledge(id),
      );

  @override
  Future<void> giveFeedback(String id, FeedbackRequestModel request) => callApi(
        api: () => client.post(ApiEndpoints.alertFeedback(id), data: request.toJson()),
        mock: () => _MockActions.giveFeedback(id, request),
      );

  @override
  Future<List<AlertModel>> getHistory(SearchFilterRequest request) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.alertsHistory, data: request.toAlertReportJson());
          return (data as List).map((e) => AlertModel.fromJson(e)).toList();
        },
        mock: () => AlertModel.mockHistoryJson.map(AlertModel.fromJson).toList()
          ..sort((a, b) => b.incidence.compareTo(a.incidence)),
      );

  @override
  Future<List<AlertSummaryRowModel>> getSummary(SearchFilterRequest request) => callApi(
        api: () async {
          final data = await client.post(ApiEndpoints.alertsSummary, data: request.toAlertReportJson());
          return AlertSummaryRowModel.listFromJson(data);
        },
        mock: AlertSummaryRowModel.mock,
      );

  @override
  Future<List<ReviewItemModel>> getReviews(String stage) => callApi(
        api: () async {
          final data = await client.get(ApiEndpoints.alertReviews, query: {'stage': stage});
          return ReviewItemModel.listFromJson(data);
        },
        mock: () => ReviewItemModel.mock(stage),
      );

  @override
  Future<void> giveVendorRemark(String id, VendorRemarkRequestModel request) => callApi(
        api: () => client.post(ApiEndpoints.alertVendorRemark(id), data: request.toJson()),
        mock: () => _MockActions.giveVendorRemark(id, request),
      );

  @override
  Future<void> giveReview(String id, ReviewRequestModel request) => callApi(
        api: () => client.post(ApiEndpoints.alertReview(id), data: request.toJson()),
        mock: () => _MockActions.giveReview(id, request),
      );

  @override
  Future<void> changeFeedback(String id, ReviewRequestModel request) => callApi(
        api: () => client.post(ApiEndpoints.alertFeedbackChange(id), data: request.toJson()),
        mock: () => _MockActions.changeFeedback(id, request),
      );

  @override
  Future<List<RepeatAlertModel>> getRepeatAlerts(SearchFilterRequest request) => callApi(
        api: () async {
          // D11 answers 400 when alert_type or asset_number is missing, and
          // has no `combine`.
          final body = {
            'alert_type': const ['ALL'],
            'asset_number': const ['ALL'],
            ...request.toJson(),
          }..remove('combine');
          final data = await client.post(ApiEndpoints.alertsRepeats, data: body);
          return RepeatAlertModel.listFromJson(data);
        },
        mock: RepeatAlertModel.mock,
      );
}

/// While mocking, applies an action to the mock lists so the next load shows
/// it, the way the backend would. Delete together with the `mock()` data.
class _MockActions {
  _MockActions._();

  static void acknowledge(String id) {
    AlertModel.mockJsonById(id)?['acknowledged'] = true;
  }

  /// The alert leaves Alert Live and goes to History; PT / F start a review.
  static void giveFeedback(String id, FeedbackRequestModel request) {
    final alert = AlertModel.mockJsonById(id);
    if (alert == null) return;
    final now = DateFormats.api(DateTime.now());
    AlertModel.mockLiveJson.remove(alert);
    alert.addAll({
      'acknowledged': true,
      'status': 'CLEARED',
      if (request.feedback != 'F')
        'rectification': request.rectifiedAt == null ? now : DateFormats.api(request.rectifiedAt!),
      'feedback': request.feedback,
      'feedbackAt': now,
      'maintainerName': 'Demo Maintainer',
      'maintainerDesignation': 'ESM',
      'maintainerMobile': '98XXXXXX21',
      'remarks': request.remarks,
    });
    AlertModel.mockHistoryJson.insert(0, alert);
    if (request.feedback == 'PT' || request.feedback == 'F') {
      ReviewItemModel.mockJson.insert(0, {
        'alert': alert,
        'stage': ReviewStages.awaitingVendor,
        'maintainerFeedback': request.feedback,
        'maintainerRemarks': request.remarks,
        'maintainerBy': 'ESM Demo Maintainer',
        'feedbackAt': now,
        'vendorDueBy': DateFormats.api(DateTime.now().add(const Duration(hours: 24))),
      });
    }
  }

  static void giveVendorRemark(String id, VendorRemarkRequestModel request) {
    final item = _reviewItem(id);
    if (item == null) return;
    item.addAll({
      'stage': ReviewStages.awaitingReview,
      'vendorRemark': request.remark,
      'vendorAt': DateFormats.api(DateTime.now()),
    });
  }

  /// Closes the review; the final feedback replaces the maintainer's in History.
  static void giveReview(String id, ReviewRequestModel request) {
    _reviewItem(id)?.addAll({
      'stage': ReviewStages.closed,
      'finalFeedback': request.feedback,
      'finalRemarks': request.remarks,
      'finalBy': 'JE/SSE',
    });
    AlertModel.mockJsonById(id)?.addAll({
      'feedback': request.feedback,
      'remarks': request.remarks,
    });
  }

  /// D10 is not live: a real alert is not in the mock lists, so say so rather
  /// than report a change that was not saved.
  static void changeFeedback(String id, ReviewRequestModel request) {
    final alert = AlertModel.mockJsonById(id);
    if (alert == null) {
      throw const ServerException('Change feedback is not connected to the server yet. Nothing was saved.');
    }
    alert.addAll({
      'change': {
        'from': alert['feedback'],
        'to': request.feedback,
        'by': 'JE/SSE',
        'at': DateFormats.api(DateTime.now()),
        'remarks': request.remarks,
      },
      'feedback': request.feedback,
      'causeCode': ?request.causeCode,
      'remarks': ?request.maintainerRemarks,
    });
  }

  static Map<String, dynamic>? _reviewItem(String alertId) {
    for (final item in ReviewItemModel.mockJson) {
      if ((item['alert'] as Map?)?['id'] == alertId) return item;
    }
    return null;
  }
}
