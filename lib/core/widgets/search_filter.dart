import '../auth/jurisdiction.dart';
import '../lookups/lookups.dart';
import '../mock/mock_models.dart';

/// "-----" in a filter = all items added together (Annex E §5 (iii)); a grouped
/// table shows "-----" in that column instead of listing items one by one.
const kCombined = '-----';

/// One filter's choice (Annex E §5, design M04):
/// - ALL ([Pick.all]): every item, each listed separately.
/// - "-----" ([Pick.combined]): every item, added together into one total.
/// - Chosen items ([Pick.of]): one or more values (multi-select).
class Pick {
  final Set<String> values;
  final bool combined;

  const Pick._(this.values, this.combined);

  static const all = Pick._(<String>{}, false);
  static const combinedAll = Pick._(<String>{}, true);

  /// Chosen values; none = ALL.
  factory Pick.of(Iterable<String> values) {
    final set = values.toSet();
    return set.isEmpty ? all : Pick._(set, false);
  }

  bool get isAll => values.isEmpty && !combined;

  /// Whether a row with value [v] passes this filter.
  bool allows(String v) => values.isEmpty || values.contains(v);

  /// Value shown in a grouped table column: "-----" when combined.
  String show(String v) => combined ? kCombined : v;

  /// Chip tap: toggles [v] in a multi-select (removing the last one = ALL).
  Pick toggle(String v) {
    final next = {...values};
    next.contains(v) ? next.remove(v) : next.add(v);
    return Pick.of(next);
  }

  /// Short text for the filter summary, e.g. "PRYJ, MJA", "-----", "All".
  String summary(String Function(String) label) {
    if (combined) return kCombined;
    if (values.isEmpty) return 'All';
    return values.map(label).join(', ');
  }

  @override
  bool operator ==(Object other) =>
      other is Pick &&
      other.combined == combined &&
      other.values.length == values.length &&
      other.values.containsAll(values);

  @override
  int get hashCode => Object.hash(combined, Object.hashAllUnordered(values));
}

/// One value a filter can offer.
class FilterOption {
  final String value;
  final String label;
  const FilterOption(this.value, [String? label]) : label = label ?? value;
}

/// A page-specific filter after Zone / Division / Station (Alert type, Asset
/// type, Asset number, Cause …). Shown as a multi-select drop-down.
class FilterField {
  final String key;
  final String label;

  /// Offer "-----" (all items combined). Only on pages whose results are
  /// grouped into totals (Summary, Performance …); on lists it means the same
  /// as ALL.
  final bool allowCombined;

  /// Values to offer, given the choices made so far ("right-hand fields show
  /// only values that fit the left-hand choices", Annex E §7).
  final List<FilterOption> Function(
    SearchFilter draft,
    Jurisdiction jurisdiction,
  )
  options;

  const FilterField({
    required this.key,
    required this.label,
    required this.options,
    this.allowCombined = false,
  });
}

/// The filter a page searches with: Zone ▸ Division ▸ Stations, the page's
/// [FilterField]s and an optional From / To date & time.
class SearchFilter {
  /// null = all within the user's jurisdiction.
  final String? zc;
  final String? dc;
  final Pick stations;
  final Map<String, Pick> picks;
  final DateTime? from;
  final DateTime? to;

  /// Month-wise results for the From / To period (report pages).
  final bool monthWise;

  const SearchFilter({
    this.zc,
    this.dc,
    this.stations = Pick.all,
    this.picks = const {},
    this.from,
    this.to,
    this.monthWise = false,
  });

  /// Starting filter for a user: fixed levels of the jurisdiction are set, the
  /// rest is ALL. [days] adds a From / To range ending now.
  factory SearchFilter.start(Jurisdiction j, {int? days}) {
    final now = DateTime.now();
    return SearchFilter(
      zc: j.zc,
      dc: j.dc,
      stations: j.sc == null ? Pick.all : Pick.of({j.sc!}),
      from: days == null
          ? null
          : DateTime(
              now.year,
              now.month,
              now.day,
            ).subtract(Duration(days: days)),
      to: days == null ? null : now,
    );
  }

  Pick operator [](String key) => picks[key] ?? Pick.all;

  bool get hasDates => from != null && to != null;

  SearchFilter copyWith({
    String? Function()? zc,
    String? Function()? dc,
    Pick? stations,
    Map<String, Pick>? picks,
    DateTime? from,
    DateTime? to,
    bool? monthWise,
  }) => SearchFilter(
    zc: zc == null ? this.zc : zc(),
    dc: dc == null ? this.dc : dc(),
    stations: stations ?? this.stations,
    picks: picks ?? this.picks,
    from: from ?? this.from,
    to: to ?? this.to,
    monthWise: monthWise ?? this.monthWise,
  );

  SearchFilter withPick(String key, Pick pick) =>
      copyWith(picks: {...picks, key: pick});

  /// Stations offered for the chosen zone / division, inside the jurisdiction.
  List<Station> stationsIn(Jurisdiction j) {
    final zone = zc == null
        ? null
        : Lookups.zones.where((z) => z.zc == zc).firstOrNull;
    final division = zone == null || dc == null
        ? null
        : zone.divisions.where((d) => d.dc == dc).firstOrNull;
    return j.stationsIn(division, zone: zone);
  }

  /// Station codes the search covers (chosen ones, else all offered).
  Set<String> stationCodes(Jurisdiction j) => stations.values.isNotEmpty
      ? stations.values
      : stationsIn(j).map((s) => s.sc).toSet();

  /// Whether a row of station [sc] (in zone [zc], division [dc]) is in the search.
  /// Always limited to the jurisdiction (Annex G note 2).
  bool matchesLocation(
    Jurisdiction j, {
    required String zc,
    required String dc,
    required String sc,
  }) =>
      j.allowsStation(sc) &&
      (this.zc == null || this.zc == zc) &&
      (this.dc == null || this.dc == dc) &&
      stations.allows(sc);

  /// Whether [t] is inside From / To (no range = always).
  bool inRange(DateTime t) =>
      (from == null || !t.isBefore(from!)) && (to == null || !t.isAfter(to!));
}
