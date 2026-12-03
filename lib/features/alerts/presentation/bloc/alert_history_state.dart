part of 'alert_history_bloc.dart';

final class AlertHistoryState extends Equatable {
  final BlocStatus status;
  final List<Alert>? alerts;
  final String? error;

  const AlertHistoryState({
    this.status = BlocStatus.initial,
    this.alerts,
    this.error,
  });

  /// True until the load finishes.
  bool get loading => status.isInitial || status.isLoading;

  AlertHistoryState copyWith({
    BlocStatus? status,
    List<Alert>? alerts,
    String? Function()? error,
  }) =>
      AlertHistoryState(
        status: status ?? this.status,
        alerts: alerts ?? this.alerts,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [status, alerts, error];
}
