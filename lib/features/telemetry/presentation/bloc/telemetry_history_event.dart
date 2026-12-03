part of 'telemetry_history_bloc.dart';

sealed class TelemetryHistoryEvent extends Equatable {
  const TelemetryHistoryEvent();

  @override
  List<Object?> get props => [];
}

/// Asset changed (or first build): load G03 parameters and limits of
/// [assetType] (asset_type_code).
final class TelemetryParametersRequested extends TelemetryHistoryEvent {
  final String assetType;
  const TelemetryParametersRequested(this.assetType);

  @override
  List<Object?> get props => [assetType];
}

/// Asset or period changed (or first build): load G02 readings.
final class TelemetryHistoryRequested extends TelemetryHistoryEvent {
  final SearchFilterRequest request;
  const TelemetryHistoryRequested(this.request);

  @override
  List<Object?> get props => [request];
}
