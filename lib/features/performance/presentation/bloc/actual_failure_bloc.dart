import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../domain/entities/actual_failures.dart';
import '../../domain/entities/actual_failures_request.dart';
import '../../domain/usecases/performance_usecases.dart';

part 'actual_failure_event.dart';
part 'actual_failure_state.dart';

/// Actual failure entry (Annex E §12): loads a station's assets for a date
/// (K02) and saves the entered failures (K03). The save result is in
/// [ActualFailureState.saveStatus].
class ActualFailureBloc extends Bloc<ActualFailureEvent, ActualFailureState> {
  final GetActualFailures getActualFailures;
  final SaveActualFailures saveActualFailures;

  ActualFailureBloc({
    required this.getActualFailures,
    required this.saveActualFailures,
  }) : super(const ActualFailureState()) {
    on<ActualFailuresRequested>(_onRequested);
    on<ActualFailuresSaved>(_onSaved);
  }

  /// Station or date changed: the previous entry is cleared.
  Future<void> _onRequested(
    ActualFailuresRequested event,
    Emitter<ActualFailureState> emit,
  ) async {
    emit(const ActualFailureState(status: BlocStatus.loading));
    final result = await getActualFailures(
      ActualFailuresQuery(station: event.station, date: actualFailureDate(event.date)),
    );
    emit(ActualFailureState(
      status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
      entry: result.toNullable(),
      error: result.getLeft().toNullable()?.message,
    ));
  }

  Future<void> _onSaved(
    ActualFailuresSaved event,
    Emitter<ActualFailureState> emit,
  ) async {
    emit(state.copyWith(saveStatus: BlocStatus.loading, saveError: () => null));
    final entry = state.entry;
    if (entry == null) {
      emit(state.copyWith(saveStatus: BlocStatus.failure, saveError: () => 'Nothing to save'));
      return;
    }
    final result = await saveActualFailures(ActualFailuresRequest(
      station: entry.station,
      date: entry.date,
      rows: event.rows,
    ));
    emit(state.copyWith(
      saveStatus: result.isRight() ? BlocStatus.success : BlocStatus.failure,
      saveError: () => result.getLeft().toNullable()?.message,
    ));
  }
}
