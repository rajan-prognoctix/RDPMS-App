part of 'equipment_room_live_bloc.dart';

sealed class EquipmentRoomLiveEvent extends Equatable {
  const EquipmentRoomLiveEvent();

  @override
  List<Object?> get props => [];
}

/// Search tapped (or first build): load I01 equipment room live for [request].
final class EquipmentRoomLiveRequested extends EquipmentRoomLiveEvent {
  final SearchFilterRequest request;
  const EquipmentRoomLiveRequested(this.request);

  @override
  List<Object?> get props => [request];
}
