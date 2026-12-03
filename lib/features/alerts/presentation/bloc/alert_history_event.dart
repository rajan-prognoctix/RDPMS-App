part of 'alert_history_bloc.dart';

sealed class AlertHistoryEvent extends Equatable {
  const AlertHistoryEvent();

  @override
  List<Object?> get props => [];
}

/// Search tapped (or first build): load D05 for the filter.
final class AlertHistoryRequested extends AlertHistoryEvent {
  final SearchFilterRequest request;
  const AlertHistoryRequested(this.request);

  @override
  List<Object?> get props => [request];
}
