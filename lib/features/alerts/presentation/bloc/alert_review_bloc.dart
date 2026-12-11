import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/alert_requests.dart';
import '../../domain/entities/review_item.dart';
import '../../domain/usecases/alerts_usecases.dart';

part 'alert_review_event.dart';
part 'alert_review_state.dart';

/// PT / F review: D07 for every stage (the chips show each count), D08 vendor
/// remark and D09 final feedback by JE/SSE. The result of a submit is in
/// [AlertReviewState.actionStatus].
class AlertReviewBloc extends Bloc<AlertReviewEvent, AlertReviewState> {
  final GetReviews getReviews;
  final GiveVendorRemark giveVendorRemark;
  final GiveReview giveReview;

  AlertReviewBloc({
    required this.getReviews,
    required this.giveVendorRemark,
    required this.giveReview,
  }) : super(const AlertReviewState()) {
    on<AlertReviewsRequested>(_onRequested);
    on<AlertVendorRemarkSubmitted>(_onVendorRemarkSubmitted);
    on<AlertReviewSubmitted>(_onReviewSubmitted);
  }

  static const _stages = [
    ReviewStages.awaitingVendor,
    ReviewStages.awaitingReview,
    ReviewStages.closed,
  ];

  Future<void> _onRequested(
    AlertReviewsRequested event,
    Emitter<AlertReviewState> emit,
  ) => _load(emit);

  /// D08. The vendor has no app role, so no screen sends this yet; it is
  /// wired so the API is reachable when a vendor screen is added.
  Future<void> _onVendorRemarkSubmitted(
    AlertVendorRemarkSubmitted event,
    Emitter<AlertReviewState> emit,
  ) async {
    _startAction(AlertReviewAction.vendorRemark, event.alertId, emit);
    await _finishAction(
      await giveVendorRemark(VendorRemarkParams(event.alertId, event.request)),
      emit,
    );
  }

  /// D09 — JE/SSE final feedback.
  Future<void> _onReviewSubmitted(
    AlertReviewSubmitted event,
    Emitter<AlertReviewState> emit,
  ) async {
    _startAction(AlertReviewAction.review, event.alertId, emit);
    await _finishAction(
      await giveReview(ReviewParams(event.alertId, event.request)),
      emit,
    );
  }

  /// [showLoader] false: reload in the background after an action, without
  /// replacing the lists by the loader.
  Future<void> _load(
    Emitter<AlertReviewState> emit, {
    bool showLoader = true,
  }) async {
    if (showLoader) {
      emit(state.copyWith(status: BlocStatus.loading, error: () => null));
    }
    final byStage = <String, List<ReviewItem>>{};
    String? error;
    for (final stage in _stages) {
      final result = await getReviews(stage);
      result.match(
        (f) => error ??= f.message,
        (items) => byStage[stage] = items,
      );
    }
    // On failure keep the lists already on screen (e.g. offline); the page
    // shows "Could not refresh" with [AlertReviewState.loadedAt].
    final keep = error != null && state.loadedAt != null;
    emit(
      state.copyWith(
        status: error == null ? BlocStatus.success : BlocStatus.failure,
        byStage: keep ? null : byStage,
        error: () => error,
        loadedAt: keep ? null : () => error == null ? DateTime.now() : null,
      ),
    );
  }

  void _startAction(
    AlertReviewAction action,
    String alertId,
    Emitter<AlertReviewState> emit,
  ) {
    emit(
      state.copyWith(
        action: () => action,
        actionAlertId: () => alertId,
        actionStatus: BlocStatus.loading,
        actionError: () => null,
      ),
    );
  }

  /// On success the stages are reloaded, as the alert moves on.
  Future<void> _finishAction(
    Either<Failure, void> result,
    Emitter<AlertReviewState> emit,
  ) async {
    final error = result.getLeft().toNullable()?.message;
    emit(
      state.copyWith(
        actionStatus: error == null ? BlocStatus.success : BlocStatus.failure,
        actionError: () => error,
      ),
    );
    if (error == null) await _load(emit, showLoader: false);
  }
}
