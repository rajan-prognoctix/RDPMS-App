part of 'equipment_room_history_bloc.dart';

final class EquipmentRoomHistoryState extends Equatable {
  final BlocStatus status;
  final List<EquipmentRoomReading>? readings;
  final String? error;

  const EquipmentRoomHistoryState({
    this.status = BlocStatus.initial,
    this.readings,
    this.error,
  });

  /// True until the first load finishes, and while a new search loads.
  bool get loading => status.isInitial || status.isLoading;

  EquipmentRoomHistoryState copyWith({
    BlocStatus? status,
    List<EquipmentRoomReading>? readings,
    String? Function()? error,
  }) =>
      EquipmentRoomHistoryState(
        status: status ?? this.status,
        readings: readings ?? this.readings,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [status, readings, error];
}
