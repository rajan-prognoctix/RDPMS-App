part of 'alert_summary_bloc.dart';

final class AlertSummaryState extends Equatable {
  final BlocStatus status;
  final List<AlertSummaryRow>? rows;
  final String? error;

  const AlertSummaryState({
    this.status = BlocStatus.initial,
    this.rows,
    this.error,
  });

  /// True until the load finishes.
  bool get loading => status.isInitial || status.isLoading;

  AlertSummaryState copyWith({
    BlocStatus? status,
    List<AlertSummaryRow>? rows,
    String? Function()? error,
  }) =>
      AlertSummaryState(
        status: status ?? this.status,
        rows: rows ?? this.rows,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [status, rows, error];
}
