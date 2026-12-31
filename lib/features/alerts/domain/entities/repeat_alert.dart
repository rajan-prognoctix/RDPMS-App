import 'package:equatable/equatable.dart';

/// Levels an alert is repeated or pushed to (Annex D §13.2–13.3), lowest first.
enum EscalationLevel {
  maintainer('MAINTAINER', 'Maintainer (ESM)'),
  jeSe('JE_SE', 'JE / SE'),
  sse('SSE', 'SSE'),
  asteDste('ASTE_DSTE', 'ASTE / DSTE'),
  officer('OFFICER', 'Higher officer');

  const EscalationLevel(this.code, this.label);
  final String code;
  final String label;

  /// Unknown or missing → [maintainer]: every alert goes there first.
  static EscalationLevel fromCode(String? code) {
    for (final l in values) {
      if (l.code == code?.toUpperCase()) return l;
    }
    return maintainer;
  }
}

/// D11 — one alert with how often it had to be sent again before feedback with
/// remarks was given (Annex D §13.2). Used to check how promptly staff respond;
/// repeats are never counted in Alert Summary or Performance.
class RepeatAlert extends Equatable {
  final String id;
  final String zone;
  final String division;
  final String station;

  /// "FAILURE" or "PREDICTIVE".
  final String alertType;
  final String assetTypeName;
  final String assetNumber;
  final DateTime? incidence;

  /// "PENDING" or "CLEARED".
  final String status;
  final DateTime? feedbackAt;

  /// Incidence to feedback, or to now while pending.
  final int responseMinutes;

  /// Repeats sent per level; the first push to a level is not a repeat.
  final Map<EscalationLevel, int> repeats;
  final int totalRepeats;

  /// Highest level the alert was sent to.
  final EscalationLevel reachedLevel;
  final String? maintainerName;

  const RepeatAlert({
    required this.id,
    required this.zone,
    required this.division,
    required this.station,
    required this.alertType,
    required this.assetTypeName,
    required this.assetNumber,
    required this.incidence,
    required this.status,
    required this.feedbackAt,
    required this.responseMinutes,
    required this.repeats,
    required this.totalRepeats,
    required this.reachedLevel,
    required this.maintainerName,
  });

  bool get isPending => status.toUpperCase() != 'CLEARED';

  @override
  List<Object?> get props => [
        id,
        zone,
        division,
        station,
        alertType,
        assetTypeName,
        assetNumber,
        incidence,
        status,
        feedbackAt,
        responseMinutes,
        repeats,
        totalRepeats,
        reachedLevel,
        maintainerName,
      ];
}
