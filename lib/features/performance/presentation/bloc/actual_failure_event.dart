part of 'actual_failure_bloc.dart';

sealed class ActualFailureEvent extends Equatable {
  const ActualFailureEvent();

  @override
  List<Object?> get props => [];
}

/// Station or date picked: load K02 for [station] on [date].
final class ActualFailuresRequested extends ActualFailureEvent {
  final String station;
  final DateTime date;
  const ActualFailuresRequested({required this.station, required this.date});

  @override
  List<Object?> get props => [station, date];
}

/// Save tapped: send K03 with the entered [rows].
final class ActualFailuresSaved extends ActualFailureEvent {
  final List<ActualFailureEntry> rows;
  const ActualFailuresSaved(this.rows);

  @override
  List<Object?> get props => [rows];
}
