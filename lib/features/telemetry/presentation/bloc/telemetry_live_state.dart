part of 'telemetry_live_bloc.dart';

final class TelemetryLiveState extends Equatable {
  final BlocStatus status;
  final TelemetryLive? live;

  /// Last-60-min readings for the Graph view (G02).
  final TelemetryHistory? trend;
  final String? error;

  /// When [live] was loaded; shown when a refresh fails.
  final DateTime? loadedAt;

  const TelemetryLiveState({
    this.status = BlocStatus.initial,
    this.live,
    this.trend,
    this.error,
    this.loadedAt,
  });

  /// True until the first load finishes.
  bool get loading => status.isInitial || status.isLoading;

  TelemetryLiveState copyWith({
    BlocStatus? status,
    TelemetryLive? live,
    TelemetryHistory? trend,
    String? Function()? error,
  }) => TelemetryLiveState(
    status: status ?? this.status,
    live: live ?? this.live,
    trend: trend ?? this.trend,
    error: error != null ? error() : this.error,
    loadedAt: loadedAt,
  );

  @override
  List<Object?> get props => [status, live, trend, error, loadedAt];
}
