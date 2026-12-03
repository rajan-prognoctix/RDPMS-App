part of 'change_password_bloc.dart';

final class ChangePasswordState extends Equatable {
  final BlocStatus status;
  final String? error;

  const ChangePasswordState({this.status = BlocStatus.initial, this.error});

  /// True while A10 is running.
  bool get saving => status.isLoading;

  /// True once the password was changed.
  bool get done => status.isSuccess;

  ChangePasswordState copyWith({
    BlocStatus? status,
    String? Function()? error,
  }) => ChangePasswordState(
    status: status ?? this.status,
    error: error != null ? error() : this.error,
  );

  @override
  List<Object?> get props => [status, error];
}
