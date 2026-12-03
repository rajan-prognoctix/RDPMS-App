import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/telemetry_history.dart';
import '../../domain/entities/telemetry_live.dart';
import '../../domain/usecases/telemetry_usecases.dart';

part 'telemetry_live_event.dart';
part 'telemetry_live_state.dart';

/// Telemetry Live: G01 latest values, plus G02 for the Graph view trend.
class TelemetryLiveBloc extends Bloc<TelemetryLiveEvent, TelemetryLiveState> {
  final GetTelemetryLive getTelemetryLive;
  final GetTelemetryHistory getTelemetryHistory;

  TelemetryLiveBloc({
    required this.getTelemetryLive,
    required this.getTelemetryHistory,
  }) : super(const TelemetryLiveState()) {
    on<TelemetryLiveRequested>(_onRequested);
  }

  /// Loads the live values (G01); with a trend request also the graph
  /// readings (G02).
  Future<void> _onRequested(
    TelemetryLiveRequested event,
    Emitter<TelemetryLiveState> emit,
  ) async {
    // Keep the previous data on screen while the new request loads.
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    final liveResult = await getTelemetryLive(event.live);
    final trend = event.trend;
    final trendResult = trend == null ? null : await getTelemetryHistory(trend);

    final error = liveResult.getLeft().toNullable()?.message ??
        trendResult?.getLeft().toNullable()?.message;
    emit(TelemetryLiveState(
      status: error == null ? BlocStatus.success : BlocStatus.failure,
      live: liveResult.toNullable(),
      trend: trendResult?.toNullable(),
      error: error,
    ));
  }
}
