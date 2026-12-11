part of 'connectivity_bloc.dart';

final class ConnectivityState extends Equatable {
  /// `initial` until the first check has finished.
  final BlocStatus status;

  /// Treated as online until the first check, so the banner doesn't flash
  /// at start-up.
  final bool isOnline;

  const ConnectivityState({
    this.status = BlocStatus.initial,
    this.isOnline = true,
  });

  ConnectivityState copyWith({BlocStatus? status, bool? isOnline}) =>
      ConnectivityState(
        status: status ?? this.status,
        isOnline: isOnline ?? this.isOnline,
      );

  @override
  List<Object?> get props => [status, isOnline];
}
