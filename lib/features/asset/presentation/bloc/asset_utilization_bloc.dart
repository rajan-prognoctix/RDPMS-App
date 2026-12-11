import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/asset_utilization.dart';
import '../../domain/usecases/asset_usecases.dart';

part 'asset_utilization_event.dart';
part 'asset_utilization_state.dart';

/// Asset Utilization page: J02 rows for the searched filter and period.
class AssetUtilizationBloc extends Bloc<AssetUtilizationEvent, AssetUtilizationState> {
  final GetAssetUtilization getAssetUtilization;

  AssetUtilizationBloc({required this.getAssetUtilization}) : super(const AssetUtilizationState()) {
    on<AssetUtilizationRequested>(_onRequested);
  }

  Future<void> _onRequested(
    AssetUtilizationRequested event,
    Emitter<AssetUtilizationState> emit,
  ) async {
    // Step 1: show the loader (the page hides the old data meanwhile).
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    final result = await getAssetUtilization(event.request);

    emit(AssetUtilizationState(
      status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
      rows: result.toNullable(),
      error: result.getLeft().toNullable()?.message,
    ));
  }
}
