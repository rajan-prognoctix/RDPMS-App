part of 'lookups_bloc.dart';

final class LookupsState extends Equatable {
  final BlocStatus status;

  /// Time of the last successful load; null until the first one.
  final DateTime? loadedAt;

  /// Lists of the last successful load (B01–B09).
  final LookupLists? lists;
  final String? error;

  const LookupsState({
    this.status = BlocStatus.initial,
    this.loadedAt,
    this.lists,
    this.error,
  });

  bool get loading => status.isLoading;

  /// B06 — alert types of the last load (empty until loaded).
  List<AlertTypeLookup> get alertTypes => lists?.alertTypes ?? const [];

  LookupsState copyWith({
    BlocStatus? status,
    DateTime? Function()? loadedAt,
    LookupLists? lists,
    String? Function()? error,
  }) =>
      LookupsState(
        status: status ?? this.status,
        loadedAt: loadedAt != null ? loadedAt() : this.loadedAt,
        lists: lists ?? this.lists,
        error: error != null ? error() : this.error,
      );

  @override
  List<Object?> get props => [status, loadedAt, lists, error];
}
