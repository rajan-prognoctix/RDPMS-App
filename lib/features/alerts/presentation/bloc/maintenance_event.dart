part of 'maintenance_bloc.dart';

sealed class MaintenanceEvent extends Equatable {
  const MaintenanceEvent();

  @override
  List<Object?> get props => [];
}

/// Search tapped (or first build): load E01 for the filter.
final class MaintenanceRequested extends MaintenanceEvent {
  final SearchFilterRequest request;
  const MaintenanceRequested(this.request);

  @override
  List<Object?> get props => [request];
}

/// ACTIVATE tapped on the form (E02). Re-activating the same asset modifies
/// its period (Annex D §5.3).
final class MaintenanceActivated extends MaintenanceEvent {
  final MaintenanceRequest request;
  const MaintenanceActivated(this.request);

  @override
  List<Object?> get props => [request];
}

/// SAVE tapped in the "Change maintenance time" sheet (E02, same asset).
final class MaintenanceChanged extends MaintenanceEvent {
  final MaintenanceRequest request;
  const MaintenanceChanged(this.request);

  @override
  List<Object?> get props => [request];
}

/// Clear confirmed for an active maintenance mode (E03).
final class MaintenanceCleared extends MaintenanceEvent {
  final String entryId;
  const MaintenanceCleared(this.entryId);

  @override
  List<Object?> get props => [entryId];
}
