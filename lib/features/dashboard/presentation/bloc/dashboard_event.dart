part of 'dashboard_bloc.dart';

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

/// Search tapped (or first build): load C01 summary and C02 server use.
final class DashboardRequested extends DashboardEvent {
  final SearchFilterRequest request;
  const DashboardRequested(this.request);

  @override
  List<Object?> get props => [request];
}

/// Pull to refresh: load C01 and C02 again for the last searched filter.
final class DashboardRefreshed extends DashboardEvent {
  const DashboardRefreshed();
}
