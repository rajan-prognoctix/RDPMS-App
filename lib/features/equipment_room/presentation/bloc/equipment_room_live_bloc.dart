import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/equipment_room_reading.dart';
import '../../domain/usecases/equipment_room_usecases.dart';

part 'equipment_room_live_event.dart';
part 'equipment_room_live_state.dart';

/// Equipment room Live: I01 latest reading per room.
class EquipmentRoomLiveBloc extends Bloc<EquipmentRoomLiveEvent, EquipmentRoomLiveState> {
  final GetEquipmentRoomLive getEquipmentRoomLive;

  EquipmentRoomLiveBloc({required this.getEquipmentRoomLive}) : super(const EquipmentRoomLiveState()) {
    on<EquipmentRoomLiveRequested>(_onRequested);
  }

  Future<void> _onRequested(
    EquipmentRoomLiveRequested event,
    Emitter<EquipmentRoomLiveState> emit,
  ) async {
    // Keep the previous rows on screen while the new search loads.
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    final result = await getEquipmentRoomLive(event.request);

    emit(EquipmentRoomLiveState(
      status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
      readings: result.toNullable(),
      error: result.getLeft().toNullable()?.message,
    ));
  }
}
