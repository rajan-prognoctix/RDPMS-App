part of 'asset_utilization_bloc.dart';

final class AssetUtilizationState extends Equatable {
  final BlocStatus status;
  final List<AssetUtilization>? rows;
  final String? error;

  const AssetUtilizationState({
    this.status = BlocStatus.initial,
    this.rows,
    this.error,
  });

  /// True until the first load finishes, and while a new search loads.
  bool get loading => status.isInitial || status.isLoading;

  AssetUtilizationState copyWith({
    BlocStatus? status,
    List<AssetUtilization>? rows,
    String? Function()? error,
  }) =>
      AssetUtilizationState(
        status: status ?? this.status,
        rows: rows ?? this.rows,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [status, rows, error];
}
