import 'package:equatable/equatable.dart';

import 'alert.dart';

/// D01 — Alert Live with counts (POST /alerts/live).
class AlertLive extends Equatable {
  final AlertCounts counts;
  final List<Alert> alerts;

  const AlertLive({required this.counts, required this.alerts});

  @override
  List<Object?> get props => [counts, alerts];
}

/// Pending alert counts shown above the Alert Live list.
class AlertCounts extends Equatable {
  final int predictive;
  final int failure;
  final int total;

  const AlertCounts({
    required this.predictive,
    required this.failure,
    required this.total,
  });

  @override
  List<Object?> get props => [predictive, failure, total];
}
