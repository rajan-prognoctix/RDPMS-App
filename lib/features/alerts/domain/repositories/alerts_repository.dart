import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../entities/alert.dart';
import '../entities/alert_detail.dart';
import '../entities/alert_live.dart';
import '../entities/alert_requests.dart';
import '../entities/alert_summary_row.dart';
import '../entities/review_item.dart';

/// Contract implemented in the data layer (D01–D09).
abstract class AlertsRepository {
  Future<Either<Failure, AlertLive>> getLiveAlerts(SearchFilterRequest request);
  Future<Either<Failure, AlertDetail>> getAlertDetail(String id);
  Future<Either<Failure, void>> acknowledge(String id);
  Future<Either<Failure, void>> giveFeedback(String id, FeedbackRequest request);
  Future<Either<Failure, List<Alert>>> getHistory(SearchFilterRequest request);
  Future<Either<Failure, List<AlertSummaryRow>>> getSummary(SearchFilterRequest request);
  Future<Either<Failure, List<ReviewItem>>> getReviews(String stage);
  Future<Either<Failure, void>> giveVendorRemark(String id, VendorRemarkRequest request);
  Future<Either<Failure, void>> giveReview(String id, ReviewRequest request);
}
