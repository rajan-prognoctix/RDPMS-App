import 'package:equatable/equatable.dart';

import '../../../../core/mock/mock_models.dart';
import 'alert.dart';

/// D07 stage names sent in `?stage=` and returned in [ReviewItem.stage].
class ReviewStages {
  ReviewStages._();

  static const awaitingVendor = 'AWAITING_VENDOR';
  static const awaitingReview = 'AWAITING_REVIEW';
  static const closed = 'CLOSED';

  /// API stage of a UI [ReviewStage].
  static String of(ReviewStage stage) => switch (stage) {
        ReviewStage.awaitingVendor => awaitingVendor,
        ReviewStage.awaitingReview => awaitingReview,
        ReviewStage.closed => closed,
      };
}

/// D07 — one PT / F alert in the review flow (GET /alerts/reviews):
/// maintainer feedback → vendor remark → JE/SSE final feedback.
class ReviewItem extends Equatable {
  final Alert alert;
  final String stage;
  final String? maintainerFeedback;
  final String? maintainerRemarks;
  final String? maintainerBy;
  final DateTime? feedbackAt;
  final String? vendorRemark;
  final DateTime? vendorAt;
  final DateTime? vendorDueBy;
  /// JE/SSE may change the feedback until; null = no time limit.
  final DateTime? reviewDueBy;

  /// The vendor's time ended without a remark.
  final bool vendorMissed;
  final String? finalFeedback;
  final String? finalRemarks;
  final String? finalBy;

  const ReviewItem({
    required this.alert,
    required this.stage,
    this.maintainerFeedback,
    this.maintainerRemarks,
    this.maintainerBy,
    this.feedbackAt,
    this.vendorRemark,
    this.vendorAt,
    this.vendorDueBy,
    this.reviewDueBy,
    this.vendorMissed = false,
    this.finalFeedback,
    this.finalRemarks,
    this.finalBy,
  });

  /// Converts the alert to the UI class, with the maintainer's feedback, for
  /// the final feedback sheet.
  RdpmsAlert toAlert() => alert.toAlert()
    ..feedback = Alert.feedbackOf(maintainerFeedback)
    ..remarks = maintainerRemarks
    ..feedbackTime = feedbackAt;

  @override
  List<Object?> get props => [
        alert,
        stage,
        maintainerFeedback,
        maintainerRemarks,
        maintainerBy,
        feedbackAt,
        vendorRemark,
        vendorAt,
        vendorDueBy,
        reviewDueBy,
        vendorMissed,
        finalFeedback,
        finalRemarks,
        finalBy,
      ];
}
