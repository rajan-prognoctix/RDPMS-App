part of 'connectivity_bloc.dart';

sealed class ConnectivityEvent extends Equatable {
  const ConnectivityEvent();

  @override
  List<Object?> get props => [];
}

/// App start: read the current status and follow every change.
final class ConnectivityStarted extends ConnectivityEvent {
  const ConnectivityStarted();
}

/// The phone's connection changed.
final class _ConnectivityChanged extends ConnectivityEvent {
  final bool isOnline;
  const _ConnectivityChanged(this.isOnline);

  @override
  List<Object?> get props => [isOnline];
}
