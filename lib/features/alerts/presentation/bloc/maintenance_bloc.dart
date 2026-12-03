import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/alert_requests.dart';
import '../../domain/entities/maintenance_entry.dart';
import '../../domain/usecases/maintenance_usecases.dart';

part 'maintenance_event.dart';
part 'maintenance_state.dart';

/// Maintenance mode: E01 active list for the searched filter, E02 activate /
/// change, E03 clear. The result of an action is in
/// [MaintenanceState.actionStatus].
class MaintenanceBloc extends Bloc<MaintenanceEvent, MaintenanceState> {
  final GetActiveMaintenance getActiveMaintenance;
  final ActivateMaintenance activateMaintenance;
  final ClearMaintenance clearMaintenance;

  MaintenanceBloc({
    required this.getActiveMaintenance,
    required this.activateMaintenance,
    required this.clearMaintenance,
  }) : super(const MaintenanceState()) {
    on<MaintenanceRequested>(_onRequested);
    on<MaintenanceActivated>(_onActivated);
    on<MaintenanceChanged>(_onChanged);
    on<MaintenanceCleared>(_onCleared);
  }

  /// Last searched filter, used after an action.
  SearchFilterRequest _request = const SearchFilterRequest();

  Future<void> _onRequested(
    MaintenanceRequested event,
    Emitter<MaintenanceState> emit,
  ) {
    _request = event.request;
    return _load(emit);
  }

  Future<void> _onActivated(
    MaintenanceActivated event,
    Emitter<MaintenanceState> emit,
  ) async {
    _startAction(MaintenanceAction.activate, event.request.assetNumber, emit);
    await _finishAction(await activateMaintenance(event.request), emit);
  }

  /// E02 with the same asset changes its period (Annex D §5.3).
  Future<void> _onChanged(
    MaintenanceChanged event,
    Emitter<MaintenanceState> emit,
  ) async {
    _startAction(MaintenanceAction.change, event.request.assetNumber, emit);
    await _finishAction(await activateMaintenance(event.request), emit);
  }

  Future<void> _onCleared(
    MaintenanceCleared event,
    Emitter<MaintenanceState> emit,
  ) async {
    final entry = state.entries?.where((e) => e.id == event.entryId).firstOrNull;
    _startAction(MaintenanceAction.clear, entry?.assetNumber, emit);
    await _finishAction(await clearMaintenance(event.entryId), emit);
  }

  Future<void> _load(Emitter<MaintenanceState> emit, {bool keepOnError = false}) async {
    // Keep the previous list on screen while it reloads.
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));
    final result = await getActiveMaintenance(_request);
    emit(state.copyWith(
      status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
      entries: result.isRight() || !keepOnError ? () => result.toNullable() : null,
      error: result.isRight() || !keepOnError
          ? () => result.getLeft().toNullable()?.message
          : null,
    ));
  }

  void _startAction(
    MaintenanceAction action,
    String? assetNumber,
    Emitter<MaintenanceState> emit,
  ) {
    emit(state.copyWith(
      action: () => action,
      actionAssetNumber: () => assetNumber,
      actionStatus: BlocStatus.loading,
      actionError: () => null,
    ));
  }

  /// On success the active list is reloaded.
  Future<void> _finishAction<T>(
    Either<Failure, T> result,
    Emitter<MaintenanceState> emit,
  ) async {
    final error = result.getLeft().toNullable()?.message;
    emit(state.copyWith(
      actionStatus: error == null ? BlocStatus.success : BlocStatus.failure,
      actionError: () => error,
    ));
    // The action succeeded, so the data on screen is still valid: keep it
    // if the follow-up reload fails.
    if (error == null) await _load(emit, keepOnError: true);
  }
}
