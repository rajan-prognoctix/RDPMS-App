part of 'maintenance_bloc.dart';

/// Command sent from Maintenance mode.
enum MaintenanceAction { activate, change, clear }

final class MaintenanceState extends Equatable {
  /// E01 load.
  final BlocStatus status;
  final List<MaintenanceEntry>? entries;
  final String? error;

  /// When [entries] was loaded; shown when a refresh fails.
  final DateTime? loadedAt;

  /// Last command, the asset number it was for, and its result.
  final MaintenanceAction? action;
  final String? actionAssetNumber;
  final BlocStatus actionStatus;
  final String? actionError;

  const MaintenanceState({
    this.status = BlocStatus.initial,
    this.entries,
    this.error,
    this.loadedAt,
    this.action,
    this.actionAssetNumber,
    this.actionStatus = BlocStatus.initial,
    this.actionError,
  });

  /// True until the load finishes.
  bool get loading => status.isInitial || status.isLoading;

  /// True while the form's ACTIVATE is being sent.
  bool get activating =>
      action == MaintenanceAction.activate && actionStatus.isLoading;

  /// Status of the last period change; [BlocStatus.initial] when the last
  /// command was something else. Read by the change sheet.
  BlocStatus get changeStatus =>
      action == MaintenanceAction.change ? actionStatus : BlocStatus.initial;

  MaintenanceState copyWith({
    BlocStatus? status,
    List<MaintenanceEntry>? Function()? entries,
    String? Function()? error,
    DateTime? Function()? loadedAt,
    MaintenanceAction? Function()? action,
    String? Function()? actionAssetNumber,
    BlocStatus? actionStatus,
    String? Function()? actionError,
  }) => MaintenanceState(
    status: status ?? this.status,
    entries: entries != null ? entries() : this.entries,
    error: error != null ? error() : this.error,
    loadedAt: loadedAt != null ? loadedAt() : this.loadedAt,
    action: action != null ? action() : this.action,
    actionAssetNumber: actionAssetNumber != null
        ? actionAssetNumber()
        : this.actionAssetNumber,
    actionStatus: actionStatus ?? this.actionStatus,
    actionError: actionError != null ? actionError() : this.actionError,
  );

  @override
  List<Object?> get props => [
    status,
    entries,
    error,
    loadedAt,
    action,
    actionAssetNumber,
    actionStatus,
    actionError,
  ];
}
