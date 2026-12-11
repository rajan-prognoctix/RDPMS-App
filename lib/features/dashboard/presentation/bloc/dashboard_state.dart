part of 'dashboard_bloc.dart';

final class DashboardState extends Equatable {
  final BlocStatus status;
  final DashboardSummary? summary;
  final ServerUtilisation? utilisation;
  final String? error;

  /// When [summary] was loaded; shown when a refresh fails.
  final DateTime? loadedAt;

  const DashboardState({
    this.status = BlocStatus.initial,
    this.summary,
    this.utilisation,
    this.error,
    this.loadedAt,
  });

  /// True until the first load finishes.
  bool get loading => status.isInitial || status.isLoading;

  DashboardState copyWith({
    BlocStatus? status,
    DashboardSummary? summary,
    ServerUtilisation? utilisation,
    String? Function()? error,
  }) => DashboardState(
    status: status ?? this.status,
    summary: summary ?? this.summary,
    utilisation: utilisation ?? this.utilisation,
    error: error != null ? error() : this.error,
    loadedAt: loadedAt,
  );

  @override
  List<Object?> get props => [status, summary, utilisation, error, loadedAt];
}
