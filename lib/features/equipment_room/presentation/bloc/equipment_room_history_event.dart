part of 'equipment_room_history_bloc.dart';

sealed class EquipmentRoomHistoryEvent extends Equatable {
  const EquipmentRoomHistoryEvent();

  @override
  List<Object?> get props => [];
}

/// Search tapped (or first build): load I02 equipment room history for [request].
final class EquipmentRoomHistoryRequested extends EquipmentRoomHistoryEvent {
  final SearchFilterRequest request;
  const EquipmentRoomHistoryRequested(this.request);

  @override
  List<Object?> get props => [request];
}
