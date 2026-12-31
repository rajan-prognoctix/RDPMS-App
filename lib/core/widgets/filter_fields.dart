import '../auth/jurisdiction.dart';
import '../lookups/lookups.dart';
import '../mock/mock_models.dart';
import 'search_filter.dart';

/// Shared filter fields for the Search sheet (Annex E §5, design M04). Lists
/// further down depend on the choices above them: asset types come from the
/// chosen stations, asset numbers from the chosen stations + asset types,
/// causes from the chosen asset types.
class FilterFields {
  FilterFields._();

  static const alertTypeKey = 'alertType';
  static const assetTypeKey = 'assetType';
  static const assetNumberKey = 'assetNumber';
  static const causeKey = 'cause';
  static const statusKey = 'status';
  static const feedbackKey = 'feedback';
  static const alertSourceKey = 'alertSource';

  /// Asset number values are `"<sc>|<asset_number_code>"`: the same asset
  /// number can exist at several stations (Annex F).
  static String assetKey(String sc, String assetNumberCode) =>
      '$sc|$assetNumberCode';

  /// `alert_type_code`: Failure / Predictive.
  static FilterField alertType({bool combined = false}) => FilterField(
    key: alertTypeKey,
    label: 'Alert type',
    allowCombined: combined,
    options: (_, _) => [for (final t in AlertType.values) FilterOption(t.code)],
  );

  /// What raised the alert (§13.8): threshold logic of Annex C or an AI/ML
  /// model. Used on Alert History, Alert Summary and Performance.
  static FilterField alertSource({bool combined = false}) => FilterField(
    key: alertSourceKey,
    label: 'Alert source',
    allowCombined: combined,
    options: (_, _) => const [
      FilterOption('LOGIC', 'Logic (Annex C)'),
      FilterOption('AI_ML', 'AI/ML model'),
    ],
  );

  /// `asset_type_code` of assets at the chosen stations.
  static FilterField assetType({bool combined = false}) => FilterField(
    key: assetTypeKey,
    label: 'Asset type',
    allowCombined: combined,
    options: (draft, j) {
      final codes = _assets(draft, j).map((a) => a.type).toSet().toList()
        ..sort();
      return [
        for (final c in codes)
          FilterOption(c, '${Lookups.assetTypeName(c)} ($c)'),
      ];
    },
  );

  /// `asset_number_code` at the chosen stations and asset types.
  static FilterField assetNumber({bool combined = false}) => FilterField(
    key: assetNumberKey,
    label: 'Asset number',
    allowCombined: combined,
    options: (draft, j) {
      final types = draft[assetTypeKey];
      final assets =
          _assets(draft, j).where((a) => types.allows(a.type)).toList()
            ..sort((a, b) => '${a.sc}${a.no}'.compareTo('${b.sc}${b.no}'));
      final multiStation = assets.map((a) => a.sc).toSet().length > 1;
      return [
        for (final a in assets)
          FilterOption(
            assetKey(a.sc, a.no),
            multiStation ? '${a.sc} · ${a.no}' : a.no,
          ),
      ];
    },
  );

  /// `cause_code` for the chosen asset types (B07 list: Annex C codes plus
  /// the codes vendors added with Zonal Railway approval).
  static FilterField cause({bool combined = false}) => FilterField(
    key: causeKey,
    label: 'Cause',
    allowCombined: combined,
    options: (draft, j) {
      final types = draft[assetTypeKey];
      final causes = <String>{
        for (final e in Lookups.causesByAssetType.entries)
          if (types.allows(e.key)) ...e.value,
      }.toList()..sort();
      return [for (final c in causes) FilterOption(c)];
    },
  );

  /// `alert_status_code`: pending / cleared.
  static FilterField alertStatus() => FilterField(
    key: statusKey,
    label: 'Alert status',
    options: (_, _) => [
      for (final s in AlertStatus.values) FilterOption(s.code),
    ],
  );

  /// `alert_feedback_code`: T / PT / F / M (Annex E p.168).
  static FilterField feedback() => FilterField(
    key: feedbackKey,
    label: 'Alert feedback',
    options: (_, _) => [
      for (final f in AlertFeedback.values)
        FilterOption(f.code, '${f.code} – ${f.label}'),
    ],
  );

  /// Assets (station, type, number) at the chosen stations, from the B05
  /// asset list.
  static List<({String sc, String type, String no})> _assets(
    SearchFilter draft,
    Jurisdiction j,
  ) {
    final stations = draft.stationCodes(j);
    final seen = <String>{};
    final out = <({String sc, String type, String no})>[];
    for (final a in Lookups.assets) {
      if (stations.contains(a.sc) && seen.add('${a.sc}|${a.assetNumberCode}')) {
        out.add((sc: a.sc, type: a.assetTypeCode, no: a.assetNumberCode));
      }
    }
    return out;
  }
}

/// Filter checks for alerts.
extension AlertSearch on SearchFilter {
  bool matchesAlert(RdpmsAlert a, Jurisdiction j, {bool dates = true}) =>
      matchesLocation(j, zc: a.zc, dc: a.dc, sc: a.sc) &&
      this[FilterFields.alertTypeKey].allows(a.type.code) &&
      this[FilterFields.assetTypeKey].allows(a.assetTypeCode) &&
      this[FilterFields.assetNumberKey].allows(
        FilterFields.assetKey(a.sc, a.assetNumberCode),
      ) &&
      this[FilterFields.causeKey].allows(a.causeCode) &&
      this[FilterFields.statusKey].allows(a.status.code) &&
      (this[FilterFields.feedbackKey].isAll ||
          (a.effectiveFeedback != null &&
              this[FilterFields.feedbackKey].allows(
                a.effectiveFeedback!.code,
              ))) &&
      (!dates || inRange(a.incidence));
}

/// Filter checks for maintenance modes (Annex E §7.4: Zone, Division, Station,
/// Asset type, Asset number).
extension MaintenanceSearch on SearchFilter {
  bool matchesMaintenance(MaintenanceMode m, Jurisdiction j) {
    // A maintenance mode only stores its station: find its zone and division.
    String zc = '', dc = '';
    for (final z in Lookups.zones) {
      for (final d in z.divisions) {
        if (d.stations.any((s) => s.sc == m.sc)) {
          zc = z.zc;
          dc = d.dc;
        }
      }
    }
    return matchesLocation(j, zc: zc, dc: dc, sc: m.sc) &&
        this[FilterFields.assetTypeKey].allows(m.assetTypeCode) &&
        this[FilterFields.assetNumberKey].allows(
          FilterFields.assetKey(m.sc, m.assetNumberCode),
        ) &&
        // Period overlaps From / To (no range = always).
        (from == null || !m.to.isBefore(from!)) &&
        (to == null || !m.from.isAfter(to!));
  }
}
