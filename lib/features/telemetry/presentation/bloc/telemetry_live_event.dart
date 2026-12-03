part of 'telemetry_live_bloc.dart';

sealed class TelemetryLiveEvent extends Equatable {
  const TelemetryLiveEvent();

  @override
  List<Object?> get props => [];
}

/// Asset or view changed (or first build): load [live] (G01) and, in the
/// Graph view, the last-60-min [trend] (G02).
final class TelemetryLiveRequested extends TelemetryLiveEvent {
  final SearchFilterRequest live;
  final SearchFilterRequest? trend;
  const TelemetryLiveRequested(this.live, {this.trend});

  @override
  List<Object?> get props => [live, trend];
}
