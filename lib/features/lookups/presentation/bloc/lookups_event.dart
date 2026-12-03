part of 'lookups_bloc.dart';

sealed class LookupsEvent extends Equatable {
  const LookupsEvent();

  @override
  List<Object?> get props => [];
}

/// After sign-in: load B01–B09. Skipped while the lists are younger than
/// [AppConstants.lookupsMaxAge], unless [force] is true.
final class LookupsRequested extends LookupsEvent {
  final bool force;
  const LookupsRequested({this.force = false});

  @override
  List<Object?> get props => [force];
}

/// After sign-out: forget the lists so the next user's sign-in reloads them
/// (they can depend on the user's jurisdiction).
final class LookupsCleared extends LookupsEvent {
  const LookupsCleared();
}
