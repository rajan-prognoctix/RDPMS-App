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
    // Keep the previous data on screen while the new search loads.
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    final result = await getHealthLive(event.request);

    emit(result.match(
      (failure) => state.copyWith(
        status: BlocStatus.failure,
        live: () => null,
        error: () => failure.message,
      ),
      (live) => state.copyWith(
        status: BlocStatus.success,
        live: () => live,
        error: () => null,
      ),
    ));
  }

  Future<void> _onPictorialRequested(
    HealthPictorialRequested event,
    Emitter<HealthLiveState> emit,
  ) async {
    emit(state.copyWith(
      pictorialStatus: BlocStatus.loading,
      pictorialError: () => null,
    ));

    final result = await getHealthPictorial(event.request);

    emit(result.match(
      (failure) => state.copyWith(
        pictorialStatus: BlocStatus.failure,
        stations: () => null,
        pictorialError: () => failure.message,
      ),
      (stations) => state.copyWith(
        pictorialStatus: BlocStatus.success,
        stations: () => stations,
        pictorialError: () => null,
      ),
    ));
  }
}
