part of 'alert_live_bloc.dart';

sealed class AlertLiveEvent extends Equatable {
  const AlertLiveEvent();

  @override
  List<Object?> get props => [];
}

/// Search tapped (or first build): load D01 for the filter.
final class AlertLiveRequested extends AlertLiveEvent {
  final SearchFilterRequest request;
  const AlertLiveRequested(this.request);

  @override
  List<Object?> get props => [request];
}

/// Reload D01 with the last searched filter (e.g. back from the detail page,
/// where feedback may have been given).
final class AlertLiveReloaded extends AlertLiveEvent {
  const AlertLiveReloaded();
}

/// Timer on the Alert Live screen: ask F02 for alerts raised since the last
/// check; when there are any, reload D01 in the background.
final class AlertLiveNewAlertsChecked extends AlertLiveEvent {
  const AlertLiveNewAlertsChecked();
}

/// Ack tapped on an alert card (D03).
final class AlertAcknowledged extends AlertLiveEvent {
  final String alertId;
  const AlertAcknowledged(this.alertId);

  @override
  List<Object?> get props => [alertId];
}

/// T / PT / F / M feedback submitted from the feedback sheet (D04).
final class AlertFeedbackSubmitted extends AlertLiveEvent {
  final String alertId;
  final FeedbackRequest request;
  const AlertFeedbackSubmitted(this.alertId, this.request);

  @override
  List<Object?> get props => [alertId, request];
}
