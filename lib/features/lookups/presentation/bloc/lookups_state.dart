part of 'lookups_bloc.dart';

final class LookupsState extends Equatable {
  /// Result of the last load.
  final BlocStatus status;

  /// Time each list was last loaded; a list not loaded yet is missing.
  final Map<LookupKind, DateTime> loadedAt;

  /// Lists being loaded now.
  final Set<LookupKind> loading;

  /// Lists whose last load failed.
  final Set<LookupKind> failed;

  /// The lists loaded so far.
  final LookupLists lists;
  final String? error;

  const LookupsState({
    this.status = BlocStatus.initial,
    this.loadedAt = const {},
    this.loading = const {},
    this.failed = const {},
    this.lists = const LookupLists(),
    this.error,
  });

  /// True when every list in [kinds] has been loaded.
  bool hasAll(Set<LookupKind> kinds) => kinds.every(loadedAt.containsKey);

  /// True when a list in [kinds] failed and none of them is loading.
  bool failedAny(Set<LookupKind> kinds) =>
      kinds.any(failed.contains) && !kinds.any(loading.contains);

  LookupsState copyWith({
    BlocStatus? status,
    Map<LookupKind, DateTime>? loadedAt,
    Set<LookupKind>? loading,
    Set<LookupKind>? failed,
    LookupLists? lists,
    String? Function()? error,
  }) => LookupsState(
    status: status ?? this.status,
    loadedAt: loadedAt ?? this.loadedAt,
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
    lists: lists ?? this.lists,
    error: error != null ? error() : this.error,
  );

  @override
  List<Object?> get props => [status, loadedAt, loading, failed, lists, error];
}
