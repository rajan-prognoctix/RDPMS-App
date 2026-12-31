import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/alert_detail.dart';
import '../../domain/entities/alert_requests.dart';
import '../../domain/usecases/alerts_usecases.dart';

part 'alert_detail_event.dart';
part 'alert_detail_state.dart';

/// Alert details: D02, D04 feedback from the bottom button and D10 change of
/// feedback by JE/SSE.
/// The feedback result is in [AlertDetailState.actionStatus].
class AlertDetailBloc extends Bloc<AlertDetailEvent, AlertDetailState> {
  final GetAlertDetail getAlertDetail;
  final GiveFeedback giveFeedback;
  final ChangeFeedback changeFeedback;

  AlertDetailBloc({
    required this.getAlertDetail,
    required this.giveFeedback,
    required this.changeFeedback,
  }) : super(const AlertDetailState()) {
    on<AlertDetailRequested>(_onRequested);
    on<AlertDetailFeedbackSubmitted>(_onFeedbackSubmitted);
    on<AlertDetailFeedbackChanged>(_onFeedbackChanged);
  }

  Future<void> _onRequested(
    AlertDetailRequested event,
    Emitter<AlertDetailState> emit,
  ) async {
    emit(state.copyWith(alertId: event.alertId));
    await _load(emit);
  }

  Future<void> _onFeedbackSubmitted(
    AlertDetailFeedbackSubmitted event,
    Emitter<AlertDetailState> emit,
  ) => _act(
    () => giveFeedback(FeedbackParams(state.alertId, event.request)),
    emit,
  );

  Future<void> _onFeedbackChanged(
    AlertDetailFeedbackChanged event,
    Emitter<AlertDetailState> emit,
  ) => _act(
    () => changeFeedback(ReviewParams(state.alertId, event.request)),
    emit,
  );

  /// Runs D04 / D10, puts the result in the state and reloads the alert.
  Future<void> _act(
    Future<Either<Failure, void>> Function() action,
    Emitter<AlertDetailState> emit,
  ) async {
    emit(
      state.copyWith(actionStatus: BlocStatus.loading, actionError: () => null),
    );
    final result = await action();
    final error = result.getLeft().toNullable()?.message;
    emit(
      state.copyWith(
        actionStatus: error == null ? BlocStatus.success : BlocStatus.failure,
        actionError: () => error,
      ),
    );
    // The alert now has feedback: reload it.
    // The action succeeded, so the data on screen is still valid: keep it
    // if the follow-up reload fails.
    if (error == null) await _load(emit, showLoader: false);
  }

  /// [showLoader] false: reload in the background after feedback, without
  /// replacing the page by the loader.
  Future<void> _load(
    Emitter<AlertDetailState> emit, {
    bool showLoader = true,
  }) async {
    // Step 1: show the loader (the page hides the old data meanwhile).
    if (showLoader) {
      emit(state.copyWith(status: BlocStatus.loading, error: () => null));
    }
    final result = await getAlertDetail(state.alertId);
    // On failure keep the alert on screen (same alert, e.g. offline or after
    // feedback); the page shows "Could not refresh" with
    // [AlertDetailState.loadedAt].
    final keep = result.isLeft() && state.detail != null;
    emit(
      state.copyWith(
        status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
        detail: keep ? null : () => result.toNullable(),
        error: () => result.getLeft().toNullable()?.message,
        loadedAt: keep ? null : () => result.isRight() ? DateTime.now() : null,
      ),
    );
  }
}
