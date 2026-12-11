import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/asset_detail.dart';
import '../../domain/usecases/asset_usecases.dart';

part 'asset_detail_event.dart';
part 'asset_detail_state.dart';

/// Asset Detail page: J01 rows for the searched filter.
class AssetDetailBloc extends Bloc<AssetDetailEvent, AssetDetailState> {
  final GetAssetDetail getAssetDetail;

  AssetDetailBloc({required this.getAssetDetail}) : super(const AssetDetailState()) {
    on<AssetDetailRequested>(_onRequested);
  }

  Future<void> _onRequested(
    AssetDetailRequested event,
    Emitter<AssetDetailState> emit,
  ) async {
    // Step 1: show the loader (the page hides the old data meanwhile).
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));

    final result = await getAssetDetail(event.request);

    emit(AssetDetailState(
      status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
      rows: result.toNullable(),
      error: result.getLeft().toNullable()?.message,
    ));
  }
}
