import 'dart:convert';

import '../utils/date_formats.dart';
import '../widgets/filter_bar.dart';
import '../widgets/filter_fields.dart';
import '../widgets/search_filter.dart';

/// Request body of every live and report API with a search bar
/// ("Common search filter", API document §1; keys follow Annexure F).
///
/// - Empty list = all values inside the user's jurisdiction.
/// - A field in [combine] = results added together, returned as "-----".
/// - [from] / [to] only on history and summary reports.
class SearchFilterRequest {
  final List<String> zone;
  final List<String> division;
  final List<String> station;
  final List<String> alertType;
  final List<String> assetType;
  final List<({String station, String asset})> assetNumber;
  final List<String> cause;
  final List<String> alertStatus;
  final List<String> alertFeedback;

  /// "LOGIC" / "AI_ML" (§13.8).
  final List<String> alertSource;
  final List<String> roomType;
  final List<String> assetMake;
  final List<String> combine;
  final DateTime? from;
  final DateTime? to;

  /// One set of rows per calendar month of the period (`group_by: month`).
  final bool monthWise;

  const SearchFilterRequest({
    this.zone = const [],
    this.division = const [],
    this.station = const [],
    this.alertType = const [],
    this.assetType = const [],
    this.assetNumber = const [],
    this.cause = const [],
    this.alertStatus = const [],
    this.alertFeedback = const [],
    this.alertSource = const [],
    this.roomType = const [],
    this.assetMake = const [],
    this.combine = const [],
    this.from,
    this.to,
    this.monthWise = false,
  });

  /// Filter keys used by pages for Equipment room type and Asset make.
  static const roomTypeKey = 'roomType';
  static const assetMakeKey = 'assetMake';

  /// Builds the body from the page's [SearchFilter].
  factory SearchFilterRequest.fromFilter(SearchFilter filter) {
    List<String> values(String key) => filter[key].values.toList();
    final combine = <String>[
      if (filter.stations.combined) 'station',
      for (final e in _combineNames.entries)
        if (filter[e.key].combined) e.value,
    ];
    return SearchFilterRequest(
      zone: [if (filter.zc != null) filter.zc!],
      division: [if (filter.dc != null) filter.dc!],
      station: filter.stations.values.toList(),
      // The API uses upper-case codes: FAILURE / PREDICTIVE, PENDING / CLEARED.
      alertType: values(FilterFields.alertTypeKey)
          .map((v) => v.toUpperCase())
          .toList(),
      assetType: values(FilterFields.assetTypeKey),
      assetNumber: [
        for (final key in values(FilterFields.assetNumberKey))
          (station: key.split('|').first, asset: key.split('|').last),
      ],
      cause: values(FilterFields.causeKey),
      alertStatus: values(FilterFields.statusKey)
          .map((v) => v.toUpperCase())
          .toList(),
      alertFeedback: values(FilterFields.feedbackKey),
      alertSource: values(FilterFields.alertSourceKey),
      roomType: values(roomTypeKey),
      assetMake: values(assetMakeKey),
      combine: combine,
      from: filter.from,
      to: filter.to,
      monthWise: filter.monthWise,
    );
  }

  /// Builds the body on pages that still use the old Zone / Division / Station
  /// `FilterBar`.
  factory SearchFilterRequest.fromLocation(
    LocationFilter location, {
    DateTime? from,
    DateTime? to,
  }) => SearchFilterRequest(
    zone: [if (location.zc != null) location.zc!],
    division: [if (location.dc != null) location.dc!],
    station: [if (location.sc != null) location.sc!],
    from: from,
    to: to,
  );

  /// Page filter key → name sent in `combine` (Swagger D06: `assetNumber`).
  static const _combineNames = {
    FilterFields.alertTypeKey: 'alertType',
    FilterFields.alertSourceKey: 'alertSource',
    FilterFields.assetTypeKey: 'assetType',
    FilterFields.assetNumberKey: 'assetNumber',
    FilterFields.causeKey: 'cause',
  };

  /// True when [other] asks for the same data (same body). Used to keep the
  /// data on screen when reloading the same search fails (offline).
  bool sameAs(SearchFilterRequest? other) =>
      other != null && jsonEncode(toJson()) == jsonEncode(other.toJson());

  /// Body with only the place keys `zone`, `division` and `station`, for
  /// APIs that take nothing else (C01 dashboard summary: all three required,
  /// `["ALL"]` = every value).
  Map<String, dynamic> toPlacesJson() {
    List<String> orAll(List<String> values) =>
        values.isEmpty ? const ['ALL'] : values;
    return {
      'zone': orAll(zone),
      'division': orAll(division),
      'station': orAll(station),
    };
  }

  /// Body of Alert History (D05) and Alert Summary (D06): there every filter
  /// is required, `["ALL"]` = no filter.
  Map<String, dynamic> toAlertReportJson() => {
    for (final key in const [
      'alert_type',
      'alert_source',
      'asset_number',
      'cause',
      'alert_status',
    ])
      key: const ['ALL'],
    'alert_feedback': alertFeedback.isEmpty ? const ['ALL'] : alertFeedback,
    ...toJson(),
  };

  /// Body as the gateway expects it (Swagger `SearchFilter`):
  /// - zone / division / station / asset_type: an empty list is sent as
  ///   `["ALL"]` (C01 and H01 reject an empty list).
  /// - other filters: left out when empty (= no filter).
  /// - asset_number: plain asset number codes, e.g. `["PT-101"]`.
  Map<String, dynamic> toJson() {
    List<String> orAll(List<String> values) =>
        values.isEmpty ? const ['ALL'] : values;
    final assetNumbers = {for (final a in assetNumber) a.asset}.toList();
    return {
      'zone': orAll(zone),
      'division': orAll(division),
      'station': orAll(station),
      if (alertType.isNotEmpty) 'alert_type': alertType,
      'asset_type': orAll(assetType),
      if (assetNumbers.isNotEmpty) 'asset_number': assetNumbers,
      if (cause.isNotEmpty) 'cause': cause,
      if (alertStatus.isNotEmpty) 'alert_status': alertStatus,
      // Alert History filters by Alert Feedback (Annex E p.168); the
      // gateway's key is `feedbacks`.
      if (alertFeedback.isNotEmpty) 'feedbacks': alertFeedback,
      if (alertSource.isNotEmpty) 'alert_source': alertSource,
      if (roomType.isNotEmpty) 'room_type': roomType,
      if (assetMake.isNotEmpty) 'asset_make': assetMake,
      'combine': combine,
      if (from != null) 'from': DateFormats.api(from!),
      if (to != null) 'to': DateFormats.api(to!),
      if (monthWise && from != null && to != null) 'group_by': 'month',
    };
  }
}
