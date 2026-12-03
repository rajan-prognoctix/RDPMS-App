part of 'telemetry_history_bloc.dart';

final class TelemetryHistoryState extends Equatable {
  /// G02 load.
  final BlocStatus status;
  final TelemetryHistory? history;
  final String? error;

  /// G03 load: parameters and limits of the selected asset type.
  final BlocStatus parametersStatus;
  final List<ParameterDef>? parameters;
  final String? parametersError;

  const TelemetryHistoryState({
    this.status = BlocStatus.initial,
    this.history,
    this.error,
    this.parametersStatus = BlocStatus.initial,
    this.parameters,
    this.parametersError,
  });

  /// True until the first G02 load finishes.
  bool get loading => status.isInitial || status.isLoading;

  /// First error of G02 or G03, for the empty state.
  String? get anyError => error ?? parametersError;

  TelemetryHistoryState copyWith({
    BlocStatus? status,
    TelemetryHistory? Function()? history,
    String? Function()? error,
    BlocStatus? parametersStatus,
    List<ParameterDef>? Function()? parameters,
    String? Function()? parametersError,
  }) =>
      TelemetryHistoryState(
        status: status ?? this.status,
        history: history != null ? history() : this.history,
        error: error != null ? error() : this.error,
        parametersStatus: parametersStatus ?? this.parametersStatus,
        parameters: parameters != null ? parameters() : this.parameters,
        parametersError: parametersError != null ? parametersError() : this.parametersError,
      );

  @override
  List<Object?> get props => [status, history, error, parametersStatus, parameters, parametersError];
}
