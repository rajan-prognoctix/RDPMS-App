part of 'actual_failure_bloc.dart';

final class ActualFailureState extends Equatable {
  /// K02 load of the station / date.
  final BlocStatus status;
  final ActualFailures? entry;
  final String? error;

  /// K03 save.
  final BlocStatus saveStatus;
  final String? saveError;

  const ActualFailureState({
    this.status = BlocStatus.initial,
    this.entry,
    this.error,
    this.saveStatus = BlocStatus.initial,
    this.saveError,
  });

  bool get loading => status.isLoading;
  bool get saving => saveStatus.isLoading;

  ActualFailureState copyWith({
    BlocStatus? status,
    ActualFailures? entry,
    String? Function()? error,
    BlocStatus? saveStatus,
    String? Function()? saveError,
  }) =>
      ActualFailureState(
        status: status ?? this.status,
        entry: entry ?? this.entry,
        error: error != null ? error() : this.error,
        saveStatus: saveStatus ?? this.saveStatus,
        saveError: saveError != null ? saveError() : this.saveError,
      );

  @override
  List<Object?> get props => [status, entry, error, saveStatus, saveError];
}
