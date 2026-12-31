import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/alert_detail.dart';
import '../../domain/entities/alert_live.dart';
import '../../domain/entities/alert_requests.dart';
import '../../domain/entities/alert_summary_row.dart';
import '../../domain/entities/new_alerts.dart';
import '../../domain/entities/repeat_alert.dart';
import '../../domain/entities/review_item.dart';
import '../../domain/repositories/alerts_repository.dart';
import '../datasources/alerts_remote_datasource.dart';
import '../models/alert_request_models.dart';

class AlertsRepositoryImpl implements AlertsRepository {
  final AlertsRemoteDataSource remote;
  AlertsRepositoryImpl({required this.remote});

  @override
  Future<Either<Failure, AlertLive>> getLiveAlerts(SearchFilterRequest request) =>
      apiCall(() => remote.getLiveAlerts(request));

  @override
  Future<Either<Failure, AlertDetail>> getAlertDetail(String id) =>
      apiCall(() => remote.getAlertDetail(id));

  @override
  Future<Either<Failure, void>> acknowledge(String id) => apiCall(() => remote.acknowledge(id));

  @override
  Future<Either<Failure, void>> giveFeedback(String id, FeedbackRequest request) =>
      apiCall(() => remote.giveFeedback(id, FeedbackRequestModel.fromEntity(request)));

  @override
  Future<Either<Failure, List<Alert>>> getHistory(SearchFilterRequest request) =>
      apiCall(() => remote.getHistory(request));

  @override
  Future<Either<Failure, List<AlertSummaryRow>>> getSummary(SearchFilterRequest request) =>
      apiCall(() => remote.getSummary(request));

  @override
  Future<Either<Failure, List<ReviewItem>>> getReviews(String stage) =>
      apiCall(() => remote.getReviews(stage));

  @override
  Future<Either<Failure, void>> giveVendorRemark(String id, VendorRemarkRequest request) =>
      apiCall(() => remote.giveVendorRemark(id, VendorRemarkRequestModel.fromEntity(request)));

  @override
  Future<Either<Failure, void>> giveReview(String id, ReviewRequest request) =>
      apiCall(() => remote.giveReview(id, ReviewRequestModel.fromEntity(request)));

  @override
  Future<Either<Failure, void>> changeFeedback(String id, ReviewRequest request) =>
      apiCall(() => remote.changeFeedback(id, ReviewRequestModel.fromEntity(request)));

  @override
  Future<Either<Failure, List<RepeatAlert>>> getRepeatAlerts(SearchFilterRequest request) =>
      apiCall(() => remote.getRepeatAlerts(request));

  @override
  Future<Either<Failure, NewAlerts>> getNewAlerts(DateTime since) =>
      apiCall(() => remote.getNewAlerts(since));
}
