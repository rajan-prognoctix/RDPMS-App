import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../domain/entities/alert_detail.dart';
import '../../domain/entities/alert_requests.dart';
import '../../domain/usecases/alerts_usecases.dart';

part 'alert_detail_event.dart';
part 'alert_detail_state.dart';

/// Alert details: D02, and D04 feedback from the bottom button.
/// The feedback result is in [AlertDetailState.actionStatus].
class AlertDetailBloc extends Bloc<AlertDetailEvent, AlertDetailState> {
  final GetAlertDetail getAlertDetail;
  final GiveFeedback giveFeedback;

  AlertDetailBloc({required this.getAlertDetail, required this.giveFeedback})
      : super(const AlertDetailState()) {
    on<AlertDetailRequested>(_onRequested);
    on<AlertDetailFeedbackSubmitted>(_onFeedbackSubmitted);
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
  ) async {
    emit(state.copyWith(actionStatus: BlocStatus.loading, actionError: () => null));
    final result = await giveFeedback(FeedbackParams(state.alertId, event.request));
    final error = result.getLeft().toNullable()?.message;
    emit(state.copyWith(
      actionStatus: error == null ? BlocStatus.success : BlocStatus.failure,
      actionError: () => error,
    ));
    // The alert now has feedback: reload it.
    // The action succeeded, so the data on screen is still valid: keep it
    // if the follow-up reload fails.
    if (error == null) await _load(emit, keepOnError: true);
  }

  Future<void> _load(Emitter<AlertDetailState> emit, {bool keepOnError = false}) async {
    // Keep the previous detail on screen while it reloads.
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));
    final result = await getAlertDetail(state.alertId);
    emit(state.copyWith(
      status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
      detail: result.isRight() || !keepOnError ? () => result.toNullable() : null,
      error: result.isRight() || !keepOnError
          ? () => result.getLeft().toNullable()?.message
          : null,
    ));
  }
}
