import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../domain/entities/alert_live.dart';
import '../../domain/entities/alert_requests.dart';
import '../../domain/usecases/alerts_usecases.dart';

part 'alert_live_event.dart';
part 'alert_live_state.dart';

/// Alert Live: D01 list for the searched filter, D03 Ack, D04 feedback.
/// The result of Ack / feedback is in [AlertLiveState.actionStatus].
class AlertLiveBloc extends Bloc<AlertLiveEvent, AlertLiveState> {
  final GetLiveAlerts getLiveAlerts;
  final AcknowledgeAlert acknowledgeAlert;
  final GiveFeedback giveFeedback;

  AlertLiveBloc({
    required this.getLiveAlerts,
    required this.acknowledgeAlert,
    required this.giveFeedback,
  }) : super(const AlertLiveState()) {
    on<AlertLiveRequested>(_onRequested);
    on<AlertLiveReloaded>(_onReloaded);
    on<AlertAcknowledged>(_onAcknowledged);
    on<AlertFeedbackSubmitted>(_onFeedbackSubmitted);
  }

  /// Last searched filter, used by [AlertLiveReloaded] and after an action.
  SearchFilterRequest _request = const SearchFilterRequest();

  Future<void> _onRequested(
    AlertLiveRequested event,
    Emitter<AlertLiveState> emit,
  ) {
    _request = event.request;
    return _load(emit);
  }

  Future<void> _onReloaded(
    AlertLiveReloaded event,
    Emitter<AlertLiveState> emit,
  ) =>
      _load(emit);

  Future<void> _onAcknowledged(
    AlertAcknowledged event,
    Emitter<AlertLiveState> emit,
  ) async {
    _startAction(AlertLiveAction.acknowledge, event.alertId, emit);
    await _finishAction(await acknowledgeAlert(event.alertId), emit);
  }

  Future<void> _onFeedbackSubmitted(
    AlertFeedbackSubmitted event,
    Emitter<AlertLiveState> emit,
  ) async {
    _startAction(AlertLiveAction.feedback, event.alertId, emit);
    await _finishAction(
      await giveFeedback(FeedbackParams(event.alertId, event.request)),
      emit,
    );
  }

  Future<void> _load(Emitter<AlertLiveState> emit, {bool keepOnError = false}) async {
    // Keep the previous list on screen while it reloads.
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));
    final result = await getLiveAlerts(_request);
    emit(state.copyWith(
      status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
      live: result.isRight() || !keepOnError ? () => result.toNullable() : null,
      error: result.isRight() || !keepOnError
          ? () => result.getLeft().toNullable()?.message
          : null,
    ));
  }

  void _startAction(
    AlertLiveAction action,
    String alertId,
    Emitter<AlertLiveState> emit,
  ) {
    emit(state.copyWith(
      action: () => action,
      actionAlertId: () => alertId,
      actionStatus: BlocStatus.loading,
      actionError: () => null,
    ));
  }

  /// On success the list is reloaded, as the action changes it.
  Future<void> _finishAction(
    Either<Failure, void> result,
    Emitter<AlertLiveState> emit,
  ) async {
    final error = result.getLeft().toNullable()?.message;
    emit(state.copyWith(
      actionStatus: error == null ? BlocStatus.success : BlocStatus.failure,
      actionError: () => error,
    ));
    // The action succeeded, so the data on screen is still valid: keep it
    // if the follow-up reload fails.
    if (error == null) await _load(emit, keepOnError: true);
  }
}
