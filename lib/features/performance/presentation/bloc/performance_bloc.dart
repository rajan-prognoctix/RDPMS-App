import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/performance.dart';
import '../../domain/usecases/performance_usecases.dart';

part 'performance_event.dart';
part 'performance_state.dart';

/// Performance page: K01 rows for the searched filter and period.
class PerformanceBloc extends Bloc<PerformanceEvent, PerformanceState> {
  final GetPerformance getPerformance;

  PerformanceBloc({required this.getPerformance}) : super(const PerformanceState()) {
    on<PerformanceRequested>(_onRequested);
  }

  Future<void> _onRequested(
    PerformanceRequested event,
    Emitter<PerformanceState> emit,
  ) async {
    // Step 1: show the loader (the page hides the old data meanwhile).
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    final result = await getPerformance(event.request);

    emit(PerformanceState(
      status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
      rows: result.toNullable(),
      error: result.getLeft().toNullable()?.message,
    ));
  }
}
