part of 'health_summary_bloc.dart';

sealed class HealthSummaryEvent extends Equatable {
  const HealthSummaryEvent();

  @override
  List<Object?> get props => [];
}

/// Search tapped (or first build): load H03 availability for the period.
final class HealthSummaryRequested extends HealthSummaryEvent {
  final SearchFilterRequest request;
  const HealthSummaryRequested(this.request);

  @override
  List<Object?> get props => [request];
}
