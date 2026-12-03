import '../../../../core/utils/date_formats.dart';
import '../../domain/entities/alert_requests.dart';

/// D04 — maintainer feedback body (POST /alerts/{id}/feedback).
class FeedbackRequestModel extends FeedbackRequest {
  const FeedbackRequestModel({
    required super.feedback,
    required super.remarks,
    super.causeCode,
    super.rectifiedAt,
  });

  factory FeedbackRequestModel.fromEntity(FeedbackRequest e) => FeedbackRequestModel(
        feedback: e.feedback,
        remarks: e.remarks,
        causeCode: e.causeCode,
        rectifiedAt: e.rectifiedAt,
      );

  Map<String, dynamic> toJson() {
    return {
      'feedback': feedback,
      if (causeCode != null) 'causeCode': causeCode,
      'remarks': remarks,
      if (rectifiedAt != null) 'rectifiedAt': DateFormats.api(rectifiedAt!),
    };
  }
}

/// D08 — vendor remark body (POST /alerts/{id}/vendor-remark).
class VendorRemarkRequestModel extends VendorRemarkRequest {
  const VendorRemarkRequestModel({required super.remark});

  factory VendorRemarkRequestModel.fromEntity(VendorRemarkRequest e) =>
      VendorRemarkRequestModel(remark: e.remark);

  Map<String, dynamic> toJson() {
    return {'remark': remark};
  }
}

/// D09 — JE/SSE final feedback body (POST /alerts/{id}/review).
class ReviewRequestModel extends ReviewRequest {
  const ReviewRequestModel({required super.feedback, required super.remarks});

  factory ReviewRequestModel.fromEntity(ReviewRequest e) =>
      ReviewRequestModel(feedback: e.feedback, remarks: e.remarks);

  Map<String, dynamic> toJson() {
    return {'feedback': feedback, 'remarks': remarks};
  }
}

/// E02 — activate or change maintenance mode body (POST /maintenance).
class MaintenanceRequestModel extends MaintenanceRequest {
  const MaintenanceRequestModel({
    required super.station,
    required super.assetNumber,
    required super.from,
    required super.to,
  });

  factory MaintenanceRequestModel.fromEntity(MaintenanceRequest e) => MaintenanceRequestModel(
        station: e.station,
        assetNumber: e.assetNumber,
        from: e.from,
        to: e.to,
      );

  Map<String, dynamic> toJson() {
    return {
      'station': station,
      'assetNumber': assetNumber,
      'from': DateFormats.api(from),
      'to': DateFormats.api(to),
    };
  }
}
