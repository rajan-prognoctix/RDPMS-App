/// Progress of an API call held in a Bloc state.
///
/// Every screen Bloc keeps one [BlocStatus] for its data load and, when the
/// screen also sends commands (Ack, feedback, save…), a second one for the
/// last command, so the UI is driven only by the state.
enum BlocStatus {
  /// Nothing requested yet.
  initial,

  /// Request in progress.
  loading,

  /// Request finished; the data / result is in the state.
  success,

  /// Request failed; the message is in the state.
  failure;

  bool get isInitial => this == BlocStatus.initial;
  bool get isLoading => this == BlocStatus.loading;
  bool get isSuccess => this == BlocStatus.success;
  bool get isFailure => this == BlocStatus.failure;
}
