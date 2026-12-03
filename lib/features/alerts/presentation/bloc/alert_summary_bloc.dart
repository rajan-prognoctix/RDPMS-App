import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/alert_summary_row.dart';
import '../../domain/usecases/alerts_usecases.dart';

part 'alert_summary_event.dart';
part 'alert_summary_state.dart';

/// Alert Summary: D06 for the searched filter.
class AlertSummaryBloc extends Bloc<AlertSummaryEvent, AlertSummaryState> {
  final GetAlertSummary getAlertSummary;

  AlertSummaryBloc({required this.getAlertSummary}) : super(const AlertSummaryState()) {
    on<AlertSummaryRequested>(_onRequested);
  }

  Future<void> _onRequested(
    AlertSummaryRequested event,
    Emitter<AlertSummaryState> emit,
  ) async {
    // Keep the previous rows on screen while the new search loads.
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));
    final result = await getAlertSummary(event.request);
    emit(AlertSummaryState(
      status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
      rows: result.toNullable(),
      error: result.getLeft().toNullable()?.message,
    ));
  }
}
