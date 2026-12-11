import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/equipment_room_reading.dart';
import '../../domain/usecases/equipment_room_usecases.dart';

part 'equipment_room_live_event.dart';
part 'equipment_room_live_state.dart';

/// Equipment room Live: I01 latest reading per room.
class EquipmentRoomLiveBloc
    extends Bloc<EquipmentRoomLiveEvent, EquipmentRoomLiveState> {
  final GetEquipmentRoomLive getEquipmentRoomLive;

  EquipmentRoomLiveBloc({required this.getEquipmentRoomLive})
    : super(const EquipmentRoomLiveState()) {
    on<EquipmentRoomLiveRequested>(_onRequested);
  }

  /// Number of the latest load; a reply of an older load is dropped, so a
  /// slow reply can't replace the data of a newer search.
  int _loadId = 0;

  Future<void> _onRequested(
    EquipmentRoomLiveRequested event,
    Emitter<EquipmentRoomLiveState> emit,
  ) async {
    // Step 1: show the loader (the page hides the old data meanwhile).
    final loadId = ++_loadId;
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    final result = await getEquipmentRoomLive(event.request);
    if (loadId != _loadId) return;

    // Reloading the same place failed (e.g. offline): keep the last data on
    // screen with its time; the page shows "Could not refresh".
    final error = result.getLeft().toNullable()?.message;
    if (error != null &&
        state.readings != null &&
        event.request.sameAs(_loadedRequest)) {
      emit(state.copyWith(status: BlocStatus.failure, error: () => error));
      return;
    }
    emit(
      EquipmentRoomLiveState(
        status: error == null ? BlocStatus.success : BlocStatus.failure,
        readings: result.toNullable(),
        error: error,
        loadedAt: error == null ? DateTime.now() : null,
      ),
    );
    _loadedRequest = error == null ? event.request : null;
  }

  /// Place of the data in the state.
  SearchFilterRequest? _loadedRequest;
}
