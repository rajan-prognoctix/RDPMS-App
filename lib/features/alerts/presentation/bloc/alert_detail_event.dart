part of 'alert_detail_bloc.dart';

sealed class AlertDetailEvent extends Equatable {
  const AlertDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Page opened: load D02 for the alert.
final class AlertDetailRequested extends AlertDetailEvent {
  final String alertId;
  const AlertDetailRequested(this.alertId);

  @override
  List<Object?> get props => [alertId];
}

/// T / PT / F / M feedback submitted for the shown alert (D04).
final class AlertDetailFeedbackSubmitted extends AlertDetailEvent {
  final FeedbackRequest request;
  const AlertDetailFeedbackSubmitted(this.request);

  @override
  List<Object?> get props => [request];
}

/// JE/SSE changed the feedback or remarks of the shown cleared alert (D10).
final class AlertDetailFeedbackChanged extends AlertDetailEvent {
  final ReviewRequest request;
  const AlertDetailFeedbackChanged(this.request);

  @override
  List<Object?> get props => [request];
}
