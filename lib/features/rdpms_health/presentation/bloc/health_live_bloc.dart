import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/health_live.dart';
import '../../domain/entities/station_health.dart';
import '../../domain/usecases/health_usecases.dart';

part 'health_live_event.dart';
part 'health_live_state.dart';

/// RDPMS Health Live: H01 totals and faults, H02 pictorial.
class HealthLiveBloc extends Bloc<HealthLiveEvent, HealthLiveState> {
  final GetHealthLive getHealthLive;
  final GetHealthPictorial getHealthPictorial;

  HealthLiveBloc({
    required this.getHealthLive,
    required this.getHealthPictorial,
  }) : super(const HealthLiveState()) {
    on<HealthLiveRequested>(_onLiveRequested);
    on<HealthPictorialRequested>(_onPictorialRequested);
  }

  Future<void> _onLiveRequested(
    HealthLiveRequested event,
    Emitter<HealthLiveState> emit,
  ) async {
    final loadId = ++_liveLoadId;
    // Step 1: show the loader (the page hides the old data meanwhile).
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    final result = await getHealthLive(event.request);
    // A newer search was started meanwhile: its reply wins.
    if (loadId != _liveLoadId) return;

    // Reloading the same place failed (e.g. offline): keep the last data on
    // screen with its time; the page shows "Could not refresh".
    final keep =
        result.isLeft() &&
        state.live != null &&
        event.request.sameAs(_loadedRequest);
    emit(
      result.match(
        (failure) => state.copyWith(
          status: BlocStatus.failure,
          live: keep ? null : () => null,
          error: () => failure.message,
          loadedAt: keep ? null : () => null,
        ),
        (live) => state.copyWith(
          status: BlocStatus.success,
          live: () => live,
          error: () => null,
          loadedAt: () => DateTime.now(),
        ),
      ),
    );
    if (!keep) _loadedRequest = result.isRight() ? event.request : null;
  }

  /// Place of [HealthLiveState.live].
  SearchFilterRequest? _loadedRequest;

  /// Numbers of the latest H01 / H02 loads; older replies are dropped.
  int _liveLoadId = 0;
  int _pictorialLoadId = 0;

  /// Place of [HealthLiveState.stations].
  SearchFilterRequest? _pictorialRequest;

  Future<void> _onPictorialRequested(
    HealthPictorialRequested event,
    Emitter<HealthLiveState> emit,
  ) async {
    final loadId = ++_pictorialLoadId;
    emit(
      state.copyWith(
        pictorialStatus: BlocStatus.loading,
        pictorialError: () => null,
      ),
    );

    final result = await getHealthPictorial(event.request);
    if (loadId != _pictorialLoadId) return;
    final keep =
        result.isLeft() && event.request.sameAs(_pictorialRequest);
    if (!keep) _pictorialRequest = result.isRight() ? event.request : null;

    emit(
      result.match(
        // Same place as the data on screen (e.g. offline): keep the stations.
        (failure) => state.copyWith(
          pictorialStatus: BlocStatus.failure,
          stations: keep ? null : () => null,
          pictorialError: () => failure.message,
        ),
        (stations) => state.copyWith(
          pictorialStatus: BlocStatus.success,
          stations: () => stations,
          pictorialError: () => null,
        ),
      ),
    );
  }
}
