import '../../../../core/utils/date_formats.dart';
import '../../../../core/utils/json_read.dart';
import '../../domain/entities/alert.dart';

/// JSON of the Alert object of the API document (D01, D02, D05, D07).
class AlertModel extends Alert {
  const AlertModel({
    required super.id,
    required super.zone,
    required super.division,
    required super.station,
    required super.alertType,
    required super.assetTypeCode,
    required super.assetTypeName,
    required super.assetNumber,
    required super.incidence,
    required super.durationMinutes,
    required super.rectification,
    required super.causeCode,
    required super.causeDetail,
    required super.acknowledged,
    super.status,
    super.feedback,
    super.feedbackAt,
    super.maintainerName,
    super.maintainerDesignation,
    super.maintainerMobile,
    super.remarks,
    super.alertSource,
    super.escalationLevel,
    super.feedbackDueBy,
    super.change,
  });

  /// Every field is read safely: a number id, a double duration or a 0/1
  /// flag in one alert must not fail the whole list.
  factory AlertModel.fromJson(Map<String, dynamic> json) {
    return AlertModel(
      id: JsonRead.str(json['id']),
      zone: JsonRead.str(json['zone']),
      division: JsonRead.str(json['division']),
      station: JsonRead.str(json['station']),
      alertType: JsonRead.str(json['alertType']),
      assetTypeCode: JsonRead.str(json['assetTypeCode']),
      assetTypeName: JsonRead.str(json['assetTypeName']),
      assetNumber: JsonRead.str(json['assetNumber']),
      incidence: DateFormats.parseApi(json['incidence']) ?? DateTime.now(),
      durationMinutes: JsonRead.integer(json['durationMinutes']),
      rectification: DateFormats.parseApi(json['rectification']),
      causeCode: JsonRead.str(json['causeCode']),
      causeDetail: JsonRead.str(json['causeDetail']),
      acknowledged: JsonRead.boolean(json['acknowledged']),
      status: JsonRead.strOrNull(json['status']),
      feedback: JsonRead.strOrNull(json['feedback']),
      feedbackAt: DateFormats.parseApi(json['feedbackAt']),
      maintainerName: JsonRead.strOrNull(json['maintainerName']),
      maintainerDesignation: JsonRead.strOrNull(json['maintainerDesignation']),
      maintainerMobile: JsonRead.strOrNull(json['maintainerMobile']),
      remarks: JsonRead.strOrNull(json['remarks']),
      alertSource: JsonRead.strOrNull(json['alertSource']),
      escalationLevel: JsonRead.strOrNull(json['escalationLevel']),
      feedbackDueBy: DateFormats.parseApi(json['feedbackDueBy']),
      change: _change(json['change']),
    );
  }

  static FeedbackChange? _change(Object? json) => json is! Map
      ? null
      : FeedbackChange(
          from: JsonRead.str(json['from']),
          to: JsonRead.str(json['to']),
          by: JsonRead.str(json['by']),
          at: DateFormats.parseApi(json['at']),
          remarks: JsonRead.str(json['remarks']),
        );

  // ---------------------------------------------------------------------------
  // Mock data (backend not deployed), in the shape of the API document.
  // ---------------------------------------------------------------------------

  /// Pending alerts (D01). Ack / feedback change this list while mocking.
  static final List<Map<String, dynamic>> mockLiveJson = [
    _mock('A1001', 'PRYJ', 'FAILURE', 'EOP', 'Point Machine', 'PT-101', 'PT N OBS',
        'Point No. PT-101 failed in Normal. Normal indication voltage at Loc failed OR point in obstruction.',
        const Duration(minutes: 42)),
    _mock('A1002', 'PRYJ', 'FAILURE', 'LED', 'Main Signal', 'S-1', 'SIG HG HPR VOLT FAIL',
        'Sig No. S-1 HG aspect failed. Voltage of HPR failed.', const Duration(hours: 1, minutes: 15)),
    _mock('A1003', 'PRYJ', 'PREDICTIVE', 'EOP', 'Point Machine', 'PT-102', 'PT N TIME HIGH',
        'Predictive alert for PT-102. Normal operation time high.', const Duration(hours: 3, minutes: 5)),
    _mock('A1004', 'PRYJ', 'PREDICTIVE', 'DCT', 'DC Track Circuit', 'TC-12', 'TC BALST/SLPR RES LOW',
        'Track ckt predictive alert for TC-12: Track relay voltage/current is low due to ballast/sleeper low resistance.',
        const Duration(hours: 5, minutes: 20)),
    _mock('A1005', 'PRYJ', 'PREDICTIVE', 'IPS', 'Integrated Power Supply', 'IPS-1', 'IPS 110 DC BATT VOLT LOW',
        'IPS 110 DC O/P voltage low while battery is on load.', const Duration(hours: 7)),
    _mock('A1006', 'MJA', 'FAILURE', 'DCT', 'DC Track Circuit', 'TC-21', 'TC TR RELAY DEFECT',
        'Track Ckt No. TC-21 failed. TR current is OK but TR relay may be defective.', const Duration(minutes: 18)),
    _mock('A1007', 'LKO', 'PREDICTIVE', 'MSE', 'MSDAC - Eldyne', 'AC-5', 'AXCO EQ VOLT LOW',
        'Axle counter equipment supply voltage low (vendor logic approved by Zonal Railway).',
        const Duration(hours: 9), zone: 'NR', division: 'LKO'),
  ];

  /// Alerts with feedback given (D05). Feedback given while mocking is added here.
  static final List<Map<String, dynamic>> mockHistoryJson = [
    _mock('A0991', 'PRYJ', 'FAILURE', 'EOP', 'Point Machine', 'PT-101', 'PT N OBS', 'Point in obstruction.',
        const Duration(days: 2, hours: 3),
        rectifiedAfter: const Duration(hours: 2),
        feedback: 'T', feedbackAfter: const Duration(hours: 3),
        remarks: 'Found stone chip between tongue and stock rail. Removed.',
        maintainer: ('Ranjan Kumar', 'ESM-III', '75XXXXXX95')),
    _mock('A0987', 'PRYJ', 'PREDICTIVE', 'DCT', 'DC Track Circuit', 'TC-101', 'TC TFC O/P VOLT LOW',
        'TFC output voltage low.', const Duration(days: 4),
        rectifiedAfter: const Duration(hours: 4),
        feedback: 'PT', feedbackAfter: const Duration(hours: 5),
        remarks: 'Loose connection at TFC terminal; charger OK.',
        maintainer: ('Suresh Yadav', 'ESM-II', '94XXXXXX10')),
    _mock('A0970', 'PRYJ', 'FAILURE', 'LED', 'Main Signal', 'S-11', 'SIG RG VOLT/CURR FAIL',
        'Sig No. S-11 RG aspect failed. Voltage or current of RG aspect failed.',
        const Duration(days: 1, hours: 6),
        rectifiedAfter: const Duration(hours: 1),
        feedback: 'F', feedbackAfter: const Duration(hours: 2),
        remarks: 'Lamp found glowing at site. No failure.',
        maintainer: ('Ranjan Kumar', 'ESM-III', '75XXXXXX95')),
    _mock('A0965', 'PRYJ', 'FAILURE', 'EOP', 'Point Machine', 'PT-103', 'PT R OBS',
        'Point No. PT-103 failed in Reverse. Reverse indication voltage at Loc failed OR point in obstruction.',
        const Duration(days: 2, hours: 2),
        rectifiedAfter: const Duration(hours: 1),
        feedback: 'F', feedbackAfter: const Duration(hours: 2),
        remarks: 'Point operated normally at site; no obstruction found.',
        maintainer: ('Amit Singh', 'ESM-I', '99XXXXXX44')),
    // Final feedback T given by JE/SSE (D09) over the maintainer's PT.
    _mock('A0952', 'PRYJ', 'PREDICTIVE', 'EOP', 'Point Machine', 'PT-104', 'PT N TIME HIGH',
        'Predictive alert for PT-104. Normal operation time high.', const Duration(days: 9),
        rectifiedAfter: const Duration(hours: 4),
        feedback: 'T', feedbackAfter: const Duration(hours: 5),
        remarks: 'Cause matches the prediction; feedback changed to T.',
        maintainer: ('Suresh Yadav', 'ESM-II', '94XXXXXX10')),
    _mock('A0975', 'MJA', 'FAILURE', 'ELC', 'Electrical Level Crossing Gate', 'LC-41', 'ELB MOTOR CURR FAIL',
        'ELB motor current failed.', const Duration(days: 6),
        rectifiedAfter: const Duration(minutes: 50),
        feedback: 'M', feedbackAfter: const Duration(hours: 2),
        remarks: 'Alert during scheduled maintenance.',
        maintainer: ('Ranjan Kumar', 'ESM-III', '75XXXXXX95')),
    _mock('A0960', 'LKO', 'PREDICTIVE', 'EOP', 'Point Machine', 'PT-11', 'PT R TIME HIGH',
        'Reverse operation time high.', const Duration(days: 8),
        status: 'PENDING',
        feedback: 'F', feedbackAfter: const Duration(hours: 4),
        remarks: 'No abnormality found at site.',
        maintainer: ('Amit Singh', 'ESM-I', '99XXXXXX44'),
        zone: 'NR', division: 'LKO'),
  ];

  /// One mock Alert as API JSON; times are relative to now.
  static Map<String, dynamic> _mock(
    String id,
    String station,
    String alertType,
    String assetTypeCode,
    String assetTypeName,
    String assetNumber,
    String causeCode,
    String causeDetail,
    Duration ago, {
    String zone = 'NCR',
    String division = 'PYRJ',
    Duration? rectifiedAfter,
    String? status,
    String? feedback,
    Duration? feedbackAfter,
    String? remarks,
    (String name, String designation, String mobile)? maintainer,
  }) {
    final incidence = DateTime.now().subtract(ago);
    final rectification = rectifiedAfter == null ? null : incidence.add(rectifiedAfter);
    final end = rectification ?? DateTime.now();
    return {
      'id': id,
      'zone': zone,
      'division': division,
      'station': station,
      'alertType': alertType,
      'assetTypeCode': assetTypeCode,
      'assetTypeName': assetTypeName,
      'assetNumber': assetNumber,
      'incidence': DateFormats.api(incidence),
      'durationMinutes': end.difference(incidence).inMinutes,
      'rectification': rectification == null ? null : DateFormats.api(rectification),
      'causeCode': causeCode,
      'causeDetail': causeDetail,
      'acknowledged': feedback != null,
      'alertSource': alertType == 'PREDICTIVE' ? 'AI_ML' : 'LOGIC',
      if (feedback == null) ...{
        'escalationLevel': ago.inMinutes < 30 ? 'MAINTAINER' : 'JE_SE',
        'feedbackDueBy': DateFormats.api(incidence.add(const Duration(hours: 6))),
      },
      if (feedback != null) ...{
        'status': status ?? 'CLEARED',
        'feedback': feedback,
        'feedbackAt': DateFormats.api(incidence.add(feedbackAfter ?? Duration.zero)),
        'maintainerName': maintainer?.$1,
        'maintainerDesignation': maintainer?.$2,
        'maintainerMobile': maintainer?.$3,
        'remarks': remarks,
      },
    };
  }

  /// Mock JSON of alert [id] from the live or history list, or null.
  static Map<String, dynamic>? mockJsonById(String id) {
    for (final json in [...mockLiveJson, ...mockHistoryJson]) {
      if (json['id'] == id) return json;
    }
    return null;
  }
}
