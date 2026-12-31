import 'package:equatable/equatable.dart';

import '../../../../core/mock/mock_models.dart';

/// The Alert object of the API document (D01, D02, D05, D07).
///
/// D05 Alert History adds [status], [feedback], [feedbackAt], the maintainer
/// fields and [remarks]; they are null in the other APIs.
class Alert extends Equatable {
  final String id;
  final String zone;
  final String division;
  final String station;

  /// "FAILURE" or "PREDICTIVE".
  final String alertType;
  final String assetTypeCode;
  final String assetTypeName;
  final String assetNumber;
  final DateTime incidence;
  final int durationMinutes;

  /// null = not rectified yet.
  final DateTime? rectification;
  final String causeCode;
  final String causeDetail;
  final bool acknowledged;

  // D05 / D02 only.
  /// "PENDING" or "CLEARED".
  final String? status;

  /// "T", "PT", "F" or "M" (the final one when JE/SSE changed it, D09).
  final String? feedback;
  final DateTime? feedbackAt;
  final String? maintainerName;
  final String? maintainerDesignation;
  final String? maintainerMobile;
  final String? remarks;

  /// "LOGIC" or "AI_ML" (§13.8); null when not sent.
  final String? alertSource;

  /// Highest level the alert was sent to ("MAINTAINER", "JE_SE", …).
  final String? escalationLevel;

  /// Feedback with remarks is due by; null = no time limit or not sent.
  final DateTime? feedbackDueBy;

  /// Last change of the feedback by JE/SSE; null when not changed.
  final FeedbackChange? change;

  const Alert({
    required this.id,
    required this.zone,
    required this.division,
    required this.station,
    required this.alertType,
    required this.assetTypeCode,
    required this.assetTypeName,
    required this.assetNumber,
    required this.incidence,
    required this.durationMinutes,
    required this.rectification,
    required this.causeCode,
    required this.causeDetail,
    required this.acknowledged,
    this.status,
    this.feedback,
    this.feedbackAt,
    this.maintainerName,
    this.maintainerDesignation,
    this.maintainerMobile,
    this.remarks,
    this.alertSource,
    this.escalationLevel,
    this.feedbackDueBy,
    this.change,
  });

  /// "LOGIC" → "Logic", "AI_ML" → "AI/ML"; "---" when not known.
  static String sourceText(String? code) => switch (code?.toUpperCase()) {
        null || '' => '---',
        'LOGIC' => 'Logic',
        'AI_ML' => 'AI/ML',
        _ => code!,
      };

  /// Converts to the UI class used by [AlertCard] and the detail page.
  RdpmsAlert toAlert() => RdpmsAlert(
        id: id,
        zc: zone,
        dc: division,
        sc: station,
        type: alertTypeOf(alertType),
        assetTypeCode: assetTypeCode,
        assetNumberCode: assetNumber,
        causeCode: causeCode,
        causeDetail: causeDetail,
        incidence: incidence,
        rectification: rectification,
        // alert_status_code is "pending" / "cleared" in the spec; the API
        // document writes it upper-case: accept both.
        status: status?.toUpperCase() == 'CLEARED' ? AlertStatus.cleared : AlertStatus.pending,
        feedback: feedbackOf(feedback),
        feedbackTime: feedbackAt,
        remarks: remarks,
        maintainerName: maintainerName,
        maintainerDesignation: maintainerDesignation,
        maintainerMobile: maintainerMobile,
        acknowledged: acknowledged,
      );

  /// "FAILURE" → [AlertType.failure], anything else → predictive.
  static AlertType alertTypeOf(String code) =>
      code.toUpperCase() == 'FAILURE' ? AlertType.failure : AlertType.predictive;

  /// "T" / "PT" / "F" / "M" → [AlertFeedback]; null when not given.
  static AlertFeedback? feedbackOf(String? code) {
    for (final f in AlertFeedback.values) {
      if (f.code == code) return f;
    }
    return null;
  }

  @override
  List<Object?> get props => [
        id,
        zone,
        division,
        station,
        alertType,
        assetTypeCode,
        assetTypeName,
        assetNumber,
        incidence,
        durationMinutes,
        rectification,
        causeCode,
        causeDetail,
        acknowledged,
        status,
        feedback,
        feedbackAt,
        maintainerName,
        maintainerDesignation,
        maintainerMobile,
        remarks,
        alertSource,
        escalationLevel,
        feedbackDueBy,
        change,
      ];
}

/// Feedback changed by JE/SSE (D09 / D10, Annex D §6–7).
class FeedbackChange extends Equatable {
  final String from;
  final String to;
  final String by;
  final DateTime? at;
  final String remarks;

  const FeedbackChange({
    required this.from,
    required this.to,
    required this.by,
    required this.at,
    required this.remarks,
  });

  @override
  List<Object?> get props => [from, to, by, at, remarks];
}
