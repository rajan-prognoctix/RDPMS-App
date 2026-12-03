part of 'alert_summary_bloc.dart';

sealed class AlertSummaryEvent extends Equatable {
  const AlertSummaryEvent();

  @override
  List<Object?> get props => [];
}

/// Search tapped (or first build): load D06 for the filter.
final class AlertSummaryRequested extends AlertSummaryEvent {
  final SearchFilterRequest request;
  const AlertSummaryRequested(this.request);

  @override
  List<Object?> get props => [request];
}
