import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/alert.dart';
import '../../domain/usecases/alerts_usecases.dart';

part 'alert_history_event.dart';
part 'alert_history_state.dart';

/// Alert History: D05 for the searched filter.
class AlertHistoryBloc extends Bloc<AlertHistoryEvent, AlertHistoryState> {
  final GetAlertHistory getAlertHistory;

  AlertHistoryBloc({required this.getAlertHistory}) : super(const AlertHistoryState()) {
    on<AlertHistoryRequested>(_onRequested);
  }

  Future<void> _onRequested(
    AlertHistoryRequested event,
    Emitter<AlertHistoryState> emit,
  ) async {
    // Keep the previous list on screen while the new search loads.
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));
    final result = await getAlertHistory(event.request);
    emit(AlertHistoryState(
      status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
      alerts: result.toNullable(),
      error: result.getLeft().toNullable()?.message,
    ));
  }
}
