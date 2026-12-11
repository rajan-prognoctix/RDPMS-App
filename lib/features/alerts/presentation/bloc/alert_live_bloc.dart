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

/// Alert Live: D01 list for the searched filter, F02 check for new alerts,
/// D03 Ack, D04 feedback.
/// The result of Ack / feedback is in [AlertLiveState.actionStatus].
class AlertLiveBloc extends Bloc<AlertLiveEvent, AlertLiveState> {
  final GetLiveAlerts getLiveAlerts;
  final AcknowledgeAlert acknowledgeAlert;
  final GiveFeedback giveFeedback;
  final GetNewAlerts getNewAlerts;

  AlertLiveBloc({
    required this.getLiveAlerts,
    required this.acknowledgeAlert,
    required this.giveFeedback,
    required this.getNewAlerts,
  }) : super(const AlertLiveState()) {
    on<AlertLiveRequested>(_onRequested);
    on<AlertLiveReloaded>(_onReloaded);
    on<AlertLiveNewAlertsChecked>(_onNewAlertsChecked);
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
  ) => _load(emit, showLoader: false);

  /// Time sent as `since` in the next F02 call: the server time of the last
  /// reply (so a wrong phone clock can't hide an alert), or the time of the
  /// first loaded list.
  DateTime? _since;
  bool _checking = false;

  Future<void> _onNewAlertsChecked(
    AlertLiveNewAlertsChecked event,
    Emitter<AlertLiveState> emit,
  ) async {
    final since = _since;
    if (since == null || _checking) return;
    _checking = true;
    try {
      final result = await getNewAlerts(since);
      final news = result.toNullable();
      if (news == null) return; // Try again at the next tick.
      _since = news.serverTime ?? DateTime.now();
      if (news.alerts.isNotEmpty) {
        await _load(emit, keepOnError: true, showLoader: false);
      }
    } finally {
      _checking = false;
    }
  }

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

  /// [showLoader] false: reload in the background (after an action, or on
  /// return from the detail page) without replacing the list by the loader.
  Future<void> _load(
    Emitter<AlertLiveState> emit, {
    bool keepOnError = false,
    bool showLoader = true,
  }) async {
    final loadId = ++_loadId;
    final request = _request;
    if (showLoader) {
      emit(state.copyWith(status: BlocStatus.loading, error: () => null));
    }
    final result = await getLiveAlerts(request);
    // A newer load was started meanwhile (new search, reload): its reply wins.
    if (loadId != _loadId) return;
    // On failure keep the list on screen when it is still valid: after an
    // action, or when the same filter was reloaded (e.g. offline). The page
    // then shows "Could not refresh" with [AlertLiveState.loadedAt].
    final keep =
        result.isLeft() &&
        state.live != null &&
        (keepOnError || request.sameAs(_loadedRequest));
    emit(
      state.copyWith(
        status: result.isRight() ? BlocStatus.success : BlocStatus.failure,
        live: keep ? null : () => result.toNullable(),
        error: () => result.getLeft().toNullable()?.message,
        loadedAt: keep ? null : () => result.isRight() ? DateTime.now() : null,
      ),
    );
    if (!keep) _loadedRequest = result.isRight() ? request : null;
    if (result.isRight()) _since ??= DateTime.now();
  }

  /// Number of the latest load; a reply of an older load is dropped, so a
  /// slow reply can't replace the data of a newer search.
  int _loadId = 0;

  /// Filter of the list in the state.
  SearchFilterRequest? _loadedRequest;

  void _startAction(
    AlertLiveAction action,
    String alertId,
    Emitter<AlertLiveState> emit,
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

  /// On success the list is reloaded, as the action changes it.
  Future<void> _finishAction(
    Either<Failure, void> result,
    Emitter<AlertLiveState> emit,
  ) async {
    final error = result.getLeft().toNullable()?.message;
    emit(
      state.copyWith(
        actionStatus: error == null ? BlocStatus.success : BlocStatus.failure,
        actionError: () => error,
      ),
    );
    // The action succeeded, so the data on screen is still valid: keep it
    // if the follow-up reload fails.
    if (error == null) await _load(emit, keepOnError: true, showLoader: false);
  }
}
