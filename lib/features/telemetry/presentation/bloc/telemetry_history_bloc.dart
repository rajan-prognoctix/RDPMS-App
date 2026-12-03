import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/parameter_def.dart';
import '../../domain/entities/telemetry_history.dart';
import '../../domain/usecases/telemetry_usecases.dart';

part 'telemetry_history_event.dart';
part 'telemetry_history_state.dart';

/// Telemetry History: G03 parameter list and limits, G02 readings.
class TelemetryHistoryBloc extends Bloc<TelemetryHistoryEvent, TelemetryHistoryState> {
  final GetParameters getParameters;
  final GetTelemetryHistory getTelemetryHistory;

  TelemetryHistoryBloc({
    required this.getParameters,
    required this.getTelemetryHistory,
  }) : super(const TelemetryHistoryState()) {
    on<TelemetryParametersRequested>(_onParametersRequested);
    on<TelemetryHistoryRequested>(_onHistoryRequested);
  }

  Future<void> _onParametersRequested(
    TelemetryParametersRequested event,
    Emitter<TelemetryHistoryState> emit,
  ) async {
    emit(state.copyWith(
      parametersStatus: BlocStatus.loading,
      parametersError: () => null,
    ));

    final result = await getParameters(event.assetType);

    emit(result.match(
      (failure) => state.copyWith(
        parametersStatus: BlocStatus.failure,
        parameters: () => null,
        parametersError: () => failure.message,
      ),
      (parameters) => state.copyWith(
        parametersStatus: BlocStatus.success,
        parameters: () => parameters,
        parametersError: () => null,
      ),
    ));
  }

  Future<void> _onHistoryRequested(
    TelemetryHistoryRequested event,
    Emitter<TelemetryHistoryState> emit,
  ) async {
    // Keep the previous readings on screen while the new request loads.
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    final result = await getTelemetryHistory(event.request);

    emit(result.match(
      (failure) => state.copyWith(
        status: BlocStatus.failure,
        history: () => null,
        error: () => failure.message,
      ),
      (history) => state.copyWith(
        status: BlocStatus.success,
        history: () => history,
        error: () => null,
      ),
    ));
  }
}
