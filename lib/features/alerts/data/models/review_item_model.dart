import '../../../../core/utils/date_formats.dart';
import '../../../../core/utils/json_read.dart';
import '../../domain/entities/review_item.dart';
import 'alert_model.dart';

/// D07 — one PT / F alert in the review flow (GET /alerts/reviews):
/// maintainer feedback → vendor remark → JE/SSE final feedback.
class ReviewItemModel extends ReviewItem {
  const ReviewItemModel({
    required super.alert,
    required super.stage,
    super.maintainerFeedback,
    super.maintainerRemarks,
    super.maintainerBy,
    super.feedbackAt,
    super.vendorRemark,
    super.vendorAt,
    super.vendorDueBy,
    super.reviewDueBy,
    super.vendorMissed,
    super.finalFeedback,
    super.finalRemarks,
    super.finalBy,
  });

  factory ReviewItemModel.fromJson(Map<String, dynamic> json) {
    return ReviewItemModel(
      alert: AlertModel.fromJson(json['alert'] ?? {}),
      stage: json['stage'] ?? '',
      maintainerFeedback: json['maintainerFeedback'],
      maintainerRemarks: json['maintainerRemarks'],
      maintainerBy: json['maintainerBy'],
      feedbackAt: DateFormats.parseApi(json['feedbackAt']),
      vendorRemark: json['vendorRemark'],
      vendorAt: DateFormats.parseApi(json['vendorAt']),
      vendorDueBy: DateFormats.parseApi(json['vendorDueBy']),
      reviewDueBy: DateFormats.parseApi(json['reviewDueBy']),
      vendorMissed: JsonRead.boolean(json['vendorMissed']),
      finalFeedback: json['finalFeedback'],
      finalRemarks: json['finalRemarks'],
      finalBy: json['finalBy'],
    );
  }

  static List<ReviewItemModel> listFromJson(Object? json) =>
      (json as List? ?? []).map((e) => ReviewItemModel.fromJson(e)).toList();

  // ---------------------------------------------------------------------------
  // Mock data (backend not deployed), in the shape of the API document.
  // ---------------------------------------------------------------------------

  /// Mock reply for [stage].
  static List<ReviewItemModel> mock(String stage) =>
      listFromJson(mockJson.where((e) => e['stage'] == stage).toList());

  /// All review items. Feedback and reviews given while mocking change this list.
  static final List<Map<String, dynamic>> mockJson = [
    _mock('A0970', ReviewStages.awaitingVendor, 'F', 'Lamp found glowing at site. No failure.',
        'ESM-III Ranjan Kumar', const Duration(days: 1, hours: 4)),
    _mock('A0965', ReviewStages.awaitingReview, 'F', 'Point operated normally at site; no obstruction found.',
        'ESM-I Amit Singh', const Duration(days: 2),
        vendorRemark: 'Reverse current stayed at 5.8 A for 9.6 s with no drop at end of stroke - '
            'obstruction pattern. Suggest checking ballast between switch and stock rail.',
        vendorAgo: const Duration(days: 1, hours: 20)),
    _mock('A0987', ReviewStages.awaitingReview, 'PT', 'Loose connection at TFC terminal; charger OK.',
        'ESM-II Suresh Yadav', const Duration(days: 3, hours: 19),
        vendorRemark: 'TFC output dipped to 7.1 V for 6 min before the alert; matches a loose terminal.',
        vendorAgo: const Duration(days: 3, hours: 12)),
    _mock('A0952', ReviewStages.closed, 'PT', 'Lubrication done; operation time back to normal.',
        'ESM-II Suresh Yadav', const Duration(days: 8, hours: 19),
        vendorRemark: 'Operation time rose from 4.2 s to 6.9 s over 3 days - friction, not obstruction.',
        vendorAgo: const Duration(days: 8, hours: 10),
        finalFeedback: 'T',
        finalRemarks: 'Cause matches the prediction; feedback changed to T.',
        finalBy: 'SSE/Sig R. K. Tiwari'),
  ];

  /// One mock review item as API JSON; times are relative to now.
  static Map<String, dynamic> _mock(
    String alertId,
    String stage,
    String feedback,
    String remarks,
    String by,
    Duration feedbackAgo, {
    String? vendorRemark,
    Duration? vendorAgo,
    String? finalFeedback,
    String? finalRemarks,
    String? finalBy,
  }) {
    final now = DateTime.now();
    final feedbackAt = now.subtract(feedbackAgo);
    return {
      'alert': AlertModel.mockJsonById(alertId),
      'stage': stage,
      'maintainerFeedback': feedback,
      'maintainerRemarks': remarks,
      'maintainerBy': by,
      'feedbackAt': DateFormats.api(feedbackAt),
      'vendorRemark': vendorRemark,
      'vendorAt': vendorAgo == null ? null : DateFormats.api(now.subtract(vendorAgo)),
      'vendorDueBy': DateFormats.api(feedbackAt.add(const Duration(hours: 24))),
      'finalFeedback': finalFeedback,
      'finalRemarks': finalRemarks,
      'finalBy': finalBy,
    };
  }
}
