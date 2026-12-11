part of 'health_live_bloc.dart';

final class HealthLiveState extends Equatable {
  /// H01 load.
  final BlocStatus status;
  final HealthLive? live;
  final String? error;

  /// When [live] was loaded; shown when a refresh fails.
  final DateTime? loadedAt;

  /// H02 load: stations for the Pictorial view.
  final BlocStatus pictorialStatus;
  final List<StationHealth>? stations;
  final String? pictorialError;

  const HealthLiveState({
    this.status = BlocStatus.initial,
    this.live,
    this.error,
    this.loadedAt,
    this.pictorialStatus = BlocStatus.initial,
    this.stations,
    this.pictorialError,
  });

  /// True until the first H01 load finishes.
  bool get loading => status.isInitial || status.isLoading;

  /// First error of H01 or H02, for the empty state.
  String? get anyError => error ?? pictorialError;

  HealthLiveState copyWith({
    BlocStatus? status,
    HealthLive? Function()? live,
    String? Function()? error,
    DateTime? Function()? loadedAt,
    BlocStatus? pictorialStatus,
    List<StationHealth>? Function()? stations,
    String? Function()? pictorialError,
  }) => HealthLiveState(
    status: status ?? this.status,
    live: live != null ? live() : this.live,
    error: error != null ? error() : this.error,
    loadedAt: loadedAt != null ? loadedAt() : this.loadedAt,
    pictorialStatus: pictorialStatus ?? this.pictorialStatus,
    stations: stations != null ? stations() : this.stations,
    pictorialError: pictorialError != null
        ? pictorialError()
        : this.pictorialError,
  );

  @override
  List<Object?> get props => [
    status,
    live,
    error,
    loadedAt,
    pictorialStatus,
    stations,
    pictorialError,
  ];
}
