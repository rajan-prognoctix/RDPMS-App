import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/alert.dart';
import '../entities/alert_detail.dart';
import '../entities/alert_live.dart';
import '../entities/alert_requests.dart';
import '../entities/alert_summary_row.dart';
import '../entities/new_alerts.dart';
import '../entities/repeat_alert.dart';
import '../entities/review_item.dart';
import '../repositories/alerts_repository.dart';

/// D01 — pending alerts with predictive / failure / total counts.
/// The Dashboard can reuse it for "Latest pending alerts".
class GetLiveAlerts implements UseCase<AlertLive, SearchFilterRequest> {
  final AlertsRepository repository;
  GetLiveAlerts(this.repository);

  @override
  Future<Either<Failure, AlertLive>> call(SearchFilterRequest params) =>
      repository.getLiveAlerts(params);
}

/// D02 — alert details; params = alert id.
class GetAlertDetail implements UseCase<AlertDetail, String> {
  final AlertsRepository repository;
  GetAlertDetail(this.repository);

  @override
  Future<Either<Failure, AlertDetail>> call(String params) =>
      repository.getAlertDetail(params);
}

/// F02 — alerts raised after a time (polling); params = since.
class GetNewAlerts implements UseCase<NewAlerts, DateTime> {
  final AlertsRepository repository;
  GetNewAlerts(this.repository);

  @override
  Future<Either<Failure, NewAlerts>> call(DateTime params) =>
      repository.getNewAlerts(params);
}

/// D03 — acknowledge an alert; params = alert id.
class AcknowledgeAlert implements UseCase<void, String> {
  final AlertsRepository repository;
  AcknowledgeAlert(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) => repository.acknowledge(params);
}

/// D04 — maintainer feedback T / PT / F / M.
class GiveFeedback implements UseCase<void, FeedbackParams> {
  final AlertsRepository repository;
  GiveFeedback(this.repository);

  @override
  Future<Either<Failure, void>> call(FeedbackParams params) =>
      repository.giveFeedback(params.alertId, params.request);
}

class FeedbackParams {
  final String alertId;
  final FeedbackRequest request;
  const FeedbackParams(this.alertId, this.request);
}

/// D05 — Alert History.
class GetAlertHistory implements UseCase<List<Alert>, SearchFilterRequest> {
  final AlertsRepository repository;
  GetAlertHistory(this.repository);

  @override
  Future<Either<Failure, List<Alert>>> call(SearchFilterRequest params) =>
      repository.getHistory(params);
}

/// D06 — Alert Summary.
class GetAlertSummary implements UseCase<List<AlertSummaryRow>, SearchFilterRequest> {
  final AlertsRepository repository;
  GetAlertSummary(this.repository);

  @override
  Future<Either<Failure, List<AlertSummaryRow>>> call(SearchFilterRequest params) =>
      repository.getSummary(params);
}

/// D11 — alerts with their repeats per level (promptness of staff).
class GetRepeatAlerts implements UseCase<List<RepeatAlert>, SearchFilterRequest> {
  final AlertsRepository repository;
  GetRepeatAlerts(this.repository);

  @override
  Future<Either<Failure, List<RepeatAlert>>> call(SearchFilterRequest params) =>
      repository.getRepeatAlerts(params);
}

/// D07 — PT / F alerts of one review stage; params = a [ReviewStages] value.
class GetReviews implements UseCase<List<ReviewItem>, String> {
  final AlertsRepository repository;
  GetReviews(this.repository);

  @override
  Future<Either<Failure, List<ReviewItem>>> call(String params) =>
      repository.getReviews(params);
}

/// D08 — vendor remark on a PT / F alert. No app screen yet: the vendor has
/// no app role.
class GiveVendorRemark implements UseCase<void, VendorRemarkParams> {
  final AlertsRepository repository;
  GiveVendorRemark(this.repository);

  @override
  Future<Either<Failure, void>> call(VendorRemarkParams params) =>
      repository.giveVendorRemark(params.alertId, params.request);
}

class VendorRemarkParams {
  final String alertId;
  final VendorRemarkRequest request;
  const VendorRemarkParams(this.alertId, this.request);
}

/// D09 — JE/SSE final feedback.
class GiveReview implements UseCase<void, ReviewParams> {
  final AlertsRepository repository;
  GiveReview(this.repository);

  @override
  Future<Either<Failure, void>> call(ReviewParams params) =>
      repository.giveReview(params.alertId, params.request);
}

/// D10 — JE/SSE change of the feedback or remarks of a cleared alert.
class ChangeFeedback implements UseCase<void, ReviewParams> {
  final AlertsRepository repository;
  ChangeFeedback(this.repository);

  @override
  Future<Either<Failure, void>> call(ReviewParams params) =>
      repository.changeFeedback(params.alertId, params.request);
}

class ReviewParams {
  final String alertId;
  final ReviewRequest request;
  const ReviewParams(this.alertId, this.request);
}
