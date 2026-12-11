part of 'alert_live_bloc.dart';

/// Command sent from Alert Live.
enum AlertLiveAction { acknowledge, feedback }

final class AlertLiveState extends Equatable {
  /// D01 load.
  final BlocStatus status;
  final AlertLive? live;
  final String? error;

  /// When [live] was loaded; shown when a refresh fails.
  final DateTime? loadedAt;

  /// Last command (Ack / feedback), the alert it was for, and its result.
  final AlertLiveAction? action;
  final String? actionAlertId;
  final BlocStatus actionStatus;
  final String? actionError;

  const AlertLiveState({
    this.status = BlocStatus.initial,
    this.live,
    this.error,
    this.loadedAt,
    this.action,
    this.actionAlertId,
    this.actionStatus = BlocStatus.initial,
    this.actionError,
  });

  /// True until the load finishes.
  bool get loading => status.isInitial || status.isLoading;

  /// Status of the last feedback; [BlocStatus.initial] when the last command
  /// was something else. Read by the feedback sheet.
  BlocStatus get feedbackStatus =>
      action == AlertLiveAction.feedback ? actionStatus : BlocStatus.initial;

  AlertLiveState copyWith({
    BlocStatus? status,
    AlertLive? Function()? live,
    String? Function()? error,
    DateTime? Function()? loadedAt,
    AlertLiveAction? Function()? action,
    String? Function()? actionAlertId,
    BlocStatus? actionStatus,
    String? Function()? actionError,
  }) => AlertLiveState(
    status: status ?? this.status,
    live: live != null ? live() : this.live,
    error: error != null ? error() : this.error,
    loadedAt: loadedAt != null ? loadedAt() : this.loadedAt,
    action: action != null ? action() : this.action,
    actionAlertId: actionAlertId != null ? actionAlertId() : this.actionAlertId,
    actionStatus: actionStatus ?? this.actionStatus,
    actionError: actionError != null ? actionError() : this.actionError,
  );

  @override
  List<Object?> get props => [
    status,
    live,
    error,
    loadedAt,
    action,
    actionAlertId,
    actionStatus,
    actionError,
  ];
}
