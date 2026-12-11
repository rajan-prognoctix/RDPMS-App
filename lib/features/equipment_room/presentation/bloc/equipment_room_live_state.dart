part of 'equipment_room_live_bloc.dart';

final class EquipmentRoomLiveState extends Equatable {
  final BlocStatus status;
  final List<EquipmentRoomReading>? readings;
  final String? error;

  /// When [readings] was loaded; shown when a refresh fails.
  final DateTime? loadedAt;

  const EquipmentRoomLiveState({
    this.status = BlocStatus.initial,
    this.readings,
    this.error,
    this.loadedAt,
  });

  /// True until the first load finishes, and while a new search loads.
  bool get loading => status.isInitial || status.isLoading;

  EquipmentRoomLiveState copyWith({
    BlocStatus? status,
    List<EquipmentRoomReading>? readings,
    String? Function()? error,
  }) => EquipmentRoomLiveState(
    status: status ?? this.status,
    readings: readings ?? this.readings,
    error: error != null ? error() : this.error,
    loadedAt: loadedAt,
  );

  @override
  List<Object?> get props => [status, readings, error, loadedAt];
}
