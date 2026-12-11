import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/entities/server_utilisation.dart';
import '../../domain/usecases/dashboard_usecases.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

/// Dashboard data for the searched filter: C01 summary and C02 server use.
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetDashboardSummary getDashboardSummary;
  final GetServerUtilisation getServerUtilisation;

  DashboardBloc({
    required this.getDashboardSummary,
    required this.getServerUtilisation,
  }) : super(const DashboardState()) {
    on<DashboardRequested>(_onRequested);
    on<DashboardRefreshed>(_onRefreshed);
  }

  /// Last searched filter, used by [DashboardRefreshed].
  SearchFilterRequest _request = const SearchFilterRequest();

  Future<void> _onRequested(
    DashboardRequested event,
    Emitter<DashboardState> emit,
  ) {
    _request = event.request;
    return _load(emit);
  }

  Future<void> _onRefreshed(
    DashboardRefreshed event,
    Emitter<DashboardState> emit,
  ) => _load(emit);

  /// Number of the latest load; a reply of an older load is dropped, so a
  /// slow reply can't replace the data of a newer search.
  int _loadId = 0;

  Future<void> _load(Emitter<DashboardState> emit) async {
    final loadId = ++_loadId;
    final request = _request;
    // Step 1: show the loader (the page hides the old data meanwhile).
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    // Step 2: C01 and C02 at the same time.
    final summaryCall = getDashboardSummary(request);
    final utilisationCall = getServerUtilisation(const NoParams());
    final summary = await summaryCall;
    final utilisation = await utilisationCall;
    if (loadId != _loadId) return;

    final error =
        summary.getLeft().toNullable()?.message ??
        utilisation.getLeft().toNullable()?.message;

    // Reloading the same filter failed (e.g. offline): keep the last data on
    // screen with its time; the page shows "Could not refresh".
    if (error != null &&
        state.summary != null &&
        request.sameAs(_loadedRequest)) {
      emit(state.copyWith(status: BlocStatus.failure, error: () => error));
      return;
    }
    emit(
      DashboardState(
        status: error == null ? BlocStatus.success : BlocStatus.failure,
        summary: summary.toNullable(),
        utilisation: utilisation.toNullable(),
        error: error,
        loadedAt: error == null ? DateTime.now() : null,
      ),
    );
    _loadedRequest = error == null ? request : null;
  }

  /// Filter of the data in the state.
  SearchFilterRequest? _loadedRequest;
}
