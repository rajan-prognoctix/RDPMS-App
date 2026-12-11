part of 'lookups_bloc.dart';

sealed class LookupsEvent extends Equatable {
  const LookupsEvent();

  @override
  List<Object?> get props => [];
}

/// A screen opened: load the [kinds] lists it needs. A list loaded less than
/// [AppConstants.lookupsMaxAge] ago, or already loading, is not called
/// again, unless [force] is true.
final class LookupsRequested extends LookupsEvent {
  final Set<LookupKind> kinds;
  final bool force;
  const LookupsRequested(this.kinds, {this.force = false});

  @override
  List<Object?> get props => [kinds, force];
}

/// After sign-out: forget the lists so the next user's screens reload them
/// (they depend on the user's jurisdiction).
final class LookupsCleared extends LookupsEvent {
  const LookupsCleared();
}
