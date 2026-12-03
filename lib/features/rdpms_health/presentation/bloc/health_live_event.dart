part of 'health_live_bloc.dart';

sealed class HealthLiveEvent extends Equatable {
  const HealthLiveEvent();

  @override
  List<Object?> get props => [];
}

/// Search tapped (or first build): load H01 totals and faulty items.
final class HealthLiveRequested extends HealthLiveEvent {
  final SearchFilterRequest request;
  const HealthLiveRequested(this.request);

  @override
  List<Object?> get props => [request];
}

/// Search tapped (or first build): load H02 stations for the Pictorial view.
final class HealthPictorialRequested extends HealthLiveEvent {
  final SearchFilterRequest request;
  const HealthPictorialRequested(this.request);

  @override
  List<Object?> get props => [request];
}
