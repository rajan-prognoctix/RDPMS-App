part of 'asset_detail_bloc.dart';

final class AssetDetailState extends Equatable {
  final BlocStatus status;
  final List<AssetDetail>? rows;
  final String? error;

  const AssetDetailState({
    this.status = BlocStatus.initial,
    this.rows,
    this.error,
  });

  /// True until the first load finishes, and while a new search loads.
  bool get loading => status.isInitial || status.isLoading;

  AssetDetailState copyWith({
    BlocStatus? status,
    List<AssetDetail>? rows,
    String? Function()? error,
  }) =>
      AssetDetailState(
        status: status ?? this.status,
        rows: rows ?? this.rows,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [status, rows, error];
}
