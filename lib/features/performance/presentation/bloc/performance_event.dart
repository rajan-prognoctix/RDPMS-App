part of 'performance_bloc.dart';

sealed class PerformanceEvent extends Equatable {
  const PerformanceEvent();

  @override
  List<Object?> get props => [];
}

/// Search tapped (or first build): load K01 performance for [request].
final class PerformanceRequested extends PerformanceEvent {
  final SearchFilterRequest request;
  const PerformanceRequested(this.request);

  @override
  List<Object?> get props => [request];
}
