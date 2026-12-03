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
  }

  Future<void> _onRequested(
    DashboardRequested event,
    Emitter<DashboardState> emit,
  ) async {
    // Keep the previous data on screen while the new search loads.
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    final summary = await getDashboardSummary(event.request);
    final utilisation = await getServerUtilisation(const NoParams());

    final error = summary.getLeft().toNullable()?.message ??
        utilisation.getLeft().toNullable()?.message;
    emit(DashboardState(
      status: error == null ? BlocStatus.success : BlocStatus.failure,
      summary: summary.toNullable(),
      utilisation: utilisation.toNullable(),
      error: error,
    ));
  }
}
