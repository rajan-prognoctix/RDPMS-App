import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/equipment_room_reading.dart';
import '../../domain/usecases/equipment_room_usecases.dart';

part 'equipment_room_history_event.dart';
part 'equipment_room_history_state.dart';

/// Equipment room History: I02 readings, newest first.
class EquipmentRoomHistoryBloc
    extends Bloc<EquipmentRoomHistoryEvent, EquipmentRoomHistoryState> {
  final GetEquipmentRoomHistory getEquipmentRoomHistory;

  EquipmentRoomHistoryBloc({required this.getEquipmentRoomHistory})
    : super(const EquipmentRoomHistoryState()) {
    on<EquipmentRoomHistoryRequested>(_onRequested);
  }

  Future<void> _onRequested(
    EquipmentRoomHistoryRequested event,
    Emitter<EquipmentRoomHistoryState> emit,
  ) async {
    // Step 1: show the loader (the page hides the old data meanwhile).
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    final result = await getEquipmentRoomHistory(event.request);

    emit(
      EquipmentRoomHistoryState(
        status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
        readings: result.toNullable(),
        error: result.getLeft().toNullable()?.message,
      ),
    );
  }
}
