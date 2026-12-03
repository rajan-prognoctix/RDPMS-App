part of 'performance_bloc.dart';

final class PerformanceState extends Equatable {
  final BlocStatus status;
  final List<Performance>? rows;
  final String? error;

  const PerformanceState({
    this.status = BlocStatus.initial,
    this.rows,
    this.error,
  });

  /// True until the first load finishes, and while a new search loads.
  bool get loading => status.isInitial || status.isLoading;

  PerformanceState copyWith({
    BlocStatus? status,
    List<Performance>? rows,
    String? Function()? error,
  }) =>
      PerformanceState(
        status: status ?? this.status,
        rows: rows ?? this.rows,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [status, rows, error];
}
