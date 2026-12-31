import 'package:equatable/equatable.dart';

/// D04 — maintainer feedback (POST /alerts/{id}/feedback).
class FeedbackRequest extends Equatable {
  /// "T", "PT", "F" or "M".
  final String feedback;

  /// Actual cause found at site; required when [feedback] is "PT".
  final String? causeCode;
  final String remarks;

  /// Optional; the backend works it out when not sent.
  final DateTime? rectifiedAt;

  const FeedbackRequest({
    required this.feedback,
    required this.remarks,
    this.causeCode,
    this.rectifiedAt,
  });

  @override
  List<Object?> get props => [feedback, causeCode, remarks, rectifiedAt];
}

/// D08 — vendor remark (POST /alerts/{id}/vendor-remark).
class VendorRemarkRequest extends Equatable {
  final String remark;

  const VendorRemarkRequest({required this.remark});

  @override
  List<Object?> get props => [remark];
}

/// D09 — JE/SSE final feedback (POST /alerts/{id}/review), and D10 — change of
/// the feedback of a cleared alert (POST /alerts/{id}/feedback/change).
class ReviewRequest extends Equatable {
  /// "T", "PT", "F" or "M".
  final String feedback;
  final String remarks;

  /// Required when [feedback] is "PT"; becomes the alert's cause.
  final String? causeCode;

  /// Corrected maintainer's remarks; null = not changed.
  final String? maintainerRemarks;

  const ReviewRequest({
    required this.feedback,
    required this.remarks,
    this.causeCode,
    this.maintainerRemarks,
  });

  @override
  List<Object?> get props => [feedback, remarks, causeCode, maintainerRemarks];
}

/// E02 — activate or change maintenance mode (POST /maintenance).
class MaintenanceRequest extends Equatable {
  final String station;
  final String assetNumber;
  final DateTime from;
  final DateTime to;

  const MaintenanceRequest({
    required this.station,
    required this.assetNumber,
    required this.from,
    required this.to,
  });

  @override
  List<Object?> get props => [station, assetNumber, from, to];
}
