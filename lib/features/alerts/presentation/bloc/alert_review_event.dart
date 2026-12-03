part of 'alert_review_bloc.dart';

sealed class AlertReviewEvent extends Equatable {
  const AlertReviewEvent();

  @override
  List<Object?> get props => [];
}

/// Tab opened: load D07 for every review stage.
final class AlertReviewsRequested extends AlertReviewEvent {
  const AlertReviewsRequested();
}

/// Vendor remark on a PT / F alert (D08). No app screen sends it yet: the
/// vendor has no app role.
final class AlertVendorRemarkSubmitted extends AlertReviewEvent {
  final String alertId;
  final VendorRemarkRequest request;
  const AlertVendorRemarkSubmitted(this.alertId, this.request);

  @override
  List<Object?> get props => [alertId, request];
}

/// JE/SSE final feedback saved from the final feedback sheet (D09).
final class AlertReviewSubmitted extends AlertReviewEvent {
  final String alertId;
  final ReviewRequest request;
  const AlertReviewSubmitted(this.alertId, this.request);

  @override
  List<Object?> get props => [alertId, request];
}
