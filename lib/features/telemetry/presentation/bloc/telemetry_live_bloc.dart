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
  /// Number of the latest load; a reply of an older load is dropped, so a
  /// slow reply can't replace the data of a newer search.
  int _loadId = 0;

  Future<void> _onRequested(
    TelemetryLiveRequested event,
    Emitter<TelemetryLiveState> emit,
  ) async {
    // Step 1: show the loader (the page hides the old data meanwhile).
    final loadId = ++_loadId;
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    // G01 and, for the Graph view, G02 at the same time.
    final liveCall = getTelemetryLive(event.live);
    final trend = event.trend;
    final trendCall = trend == null ? null : getTelemetryHistory(trend);
    final liveResult = await liveCall;
    final trendResult = await trendCall;
    if (loadId != _loadId) return;

    final error =
        liveResult.getLeft().toNullable()?.message ??
        trendResult?.getLeft().toNullable()?.message;
    // Reloading the same asset failed (e.g. offline): keep the last values
    // on screen with their time; the page shows "Could not refresh".
    if (error != null &&
        state.live != null &&
        event.live.sameAs(_loadedRequest)) {
      emit(state.copyWith(status: BlocStatus.failure, error: () => error));
      return;
    }
    emit(
      TelemetryLiveState(
        status: error == null ? BlocStatus.success : BlocStatus.failure,
        live: liveResult.toNullable(),
        trend: trendResult?.toNullable(),
        error: error,
        loadedAt: error == null ? DateTime.now() : null,
      ),
    );
    _loadedRequest = error == null ? event.live : null;
  }

  /// Asset of the values in the state.
  SearchFilterRequest? _loadedRequest;
}
