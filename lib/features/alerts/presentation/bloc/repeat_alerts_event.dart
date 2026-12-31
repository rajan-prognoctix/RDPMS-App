part of 'repeat_alerts_bloc.dart';

sealed class RepeatAlertsEvent extends Equatable {
  const RepeatAlertsEvent();

  @override
  List<Object?> get props => [];
}

/// Search tapped (or first build): load D11 for the filter.
final class RepeatAlertsRequested extends RepeatAlertsEvent {
  final SearchFilterRequest request;
  const RepeatAlertsRequested(this.request);

  @override
  List<Object?> get props => [request];
}
