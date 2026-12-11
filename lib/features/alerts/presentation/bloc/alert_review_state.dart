part of 'alert_review_bloc.dart';

/// Command sent from PT / F review.
enum AlertReviewAction { vendorRemark, review }

final class AlertReviewState extends Equatable {
  /// D07 load.
  final BlocStatus status;

  /// [ReviewStages] value → items in that stage.
  final Map<String, List<ReviewItem>> byStage;
  final String? error;

  /// When [byStage] was loaded; shown when a refresh fails.
  final DateTime? loadedAt;

  /// Last command (vendor remark / final feedback), its alert and result.
  final AlertReviewAction? action;
  final String? actionAlertId;
  final BlocStatus actionStatus;
  final String? actionError;

  const AlertReviewState({
    this.status = BlocStatus.initial,
    this.byStage = const {},
    this.error,
    this.loadedAt,
    this.action,
    this.actionAlertId,
    this.actionStatus = BlocStatus.initial,
    this.actionError,
  });

  /// True until the load finishes.
  bool get loading => status.isInitial || status.isLoading;

  List<ReviewItem> items(String stage) => byStage[stage] ?? const [];

  /// Status of the last JE/SSE final feedback; [BlocStatus.initial] when the
  /// last command was something else. Read by the final feedback sheet.
  BlocStatus get reviewStatus =>
      action == AlertReviewAction.review ? actionStatus : BlocStatus.initial;

  AlertReviewState copyWith({
    BlocStatus? status,
    Map<String, List<ReviewItem>>? byStage,
    String? Function()? error,
    DateTime? Function()? loadedAt,
    AlertReviewAction? Function()? action,
    String? Function()? actionAlertId,
    BlocStatus? actionStatus,
    String? Function()? actionError,
  }) => AlertReviewState(
    status: status ?? this.status,
    byStage: byStage ?? this.byStage,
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
    byStage,
    error,
    loadedAt,
    action,
    actionAlertId,
    actionStatus,
    actionError,
  ];
}
