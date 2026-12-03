part of 'health_summary_bloc.dart';

final class HealthSummaryState extends Equatable {
  final BlocStatus status;
  final List<HealthSummaryRow>? rows;
  final String? error;

  const HealthSummaryState({
    this.status = BlocStatus.initial,
    this.rows,
    this.error,
  });

  /// True until the first load finishes.
  bool get loading => status.isInitial || status.isLoading;

  HealthSummaryState copyWith({
    BlocStatus? status,
    List<HealthSummaryRow>? rows,
    String? Function()? error,
  }) =>
      HealthSummaryState(
        status: status ?? this.status,
        rows: rows ?? this.rows,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [status, rows, error];
}
