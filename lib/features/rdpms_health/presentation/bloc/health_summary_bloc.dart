import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/health_summary_row.dart';
import '../../domain/usecases/health_usecases.dart';

part 'health_summary_event.dart';
part 'health_summary_state.dart';

/// RDPMS Health Summary: H03 % availability.
class HealthSummaryBloc extends Bloc<HealthSummaryEvent, HealthSummaryState> {
  final GetHealthSummary getHealthSummary;

  HealthSummaryBloc({required this.getHealthSummary}) : super(const HealthSummaryState()) {
    on<HealthSummaryRequested>(_onRequested);
  }

  Future<void> _onRequested(
    HealthSummaryRequested event,
    Emitter<HealthSummaryState> emit,
  ) async {
    // Step 1: show the loader (the page hides the old data meanwhile).
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    final result = await getHealthSummary(event.request);

    emit(HealthSummaryState(
      status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
      rows: result.toNullable(),
      error: result.getLeft().toNullable()?.message,
    ));
  }
}
