part of 'repeat_alerts_bloc.dart';

final class RepeatAlertsState extends Equatable {
  final BlocStatus status;
  final List<RepeatAlert>? alerts;
  final String? error;

  const RepeatAlertsState({
    this.status = BlocStatus.initial,
    this.alerts,
    this.error,
  });

  /// True until the load finishes.
  bool get loading => status.isInitial || status.isLoading;

  RepeatAlertsState copyWith({
    BlocStatus? status,
    List<RepeatAlert>? alerts,
    String? Function()? error,
  }) =>
      RepeatAlertsState(
        status: status ?? this.status,
        alerts: alerts ?? this.alerts,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [status, alerts, error];
}
