part of 'alert_detail_bloc.dart';

final class AlertDetailState extends Equatable {
  /// The alert shown on the page.
  final String alertId;

  /// D02 load.
  final BlocStatus status;
  final AlertDetail? detail;
  final String? error;

  /// Last feedback (D04) and its result.
  final BlocStatus actionStatus;
  final String? actionError;

  const AlertDetailState({
    this.alertId = '',
    this.status = BlocStatus.initial,
    this.detail,
    this.error,
    this.actionStatus = BlocStatus.initial,
    this.actionError,
  });

  /// True until the load finishes.
  bool get loading => status.isInitial || status.isLoading;

  /// Status of the last feedback. Read by the feedback sheet.
  BlocStatus get feedbackStatus => actionStatus;

  AlertDetailState copyWith({
    String? alertId,
    BlocStatus? status,
    AlertDetail? Function()? detail,
    String? Function()? error,
    BlocStatus? actionStatus,
    String? Function()? actionError,
  }) =>
      AlertDetailState(
        alertId: alertId ?? this.alertId,
        status: status ?? this.status,
        detail: detail != null ? detail() : this.detail,
        error: error != null ? error() : this.error,
        actionStatus: actionStatus ?? this.actionStatus,
        actionError: actionError != null ? actionError() : this.actionError,
      );

  @override
  List<Object?> get props =>
      [alertId, status, detail, error, actionStatus, actionError];
}
