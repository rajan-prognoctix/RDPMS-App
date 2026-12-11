import 'package:flutter/widgets.dart';

import '../lookups/lookups.dart';
import '../mock/mock_models.dart';
import '../widgets/filter_bar.dart';

/// The zone / division / station a signed-in user may see (§11.6, Annex G
/// note 2: Div/Zone icons "as per their role and jurisdiction"). A null level
/// is open (ALL); a set level is fixed for the user.
///
/// - Admin, Head Quarter: their zone
/// - Division: their zone + division
/// - Station: their zone + division + station
/// - Guest: the zone / division they were given
///
/// The server may send only the lowest level (a Station user gets
/// `{"zones": [], "divisions": [], "stations": ["LKO"]}`). The missing
/// zone / division are then found from the search lists (B01–B03) when they
/// are read, so they are right once a screen has loaded its lists.
class Jurisdiction {
  final String? _zc;
  final String? _dc;
  final String? _sc;

  const Jurisdiction({String? zc, String? dc, String? sc}) : this._(zc, dc, sc);

  const Jurisdiction._(this._zc, this._dc, this._sc);

  /// The user's station (null = all stations in [dc]).
  String? get sc => _sc;

  /// The user's division: as sent, else the division of [sc].
  String? get dc => _dc ?? _place(_sc)?.dc;

  /// The user's zone: as sent, else the zone of [sc] or [dc].
  String? get zc => _zc ?? _place(_sc)?.zc ?? _zoneOfDivision(_dc);

  /// Zone and division of station [stationCode] in the search lists.
  static ({String zc, String dc})? _place(String? stationCode) {
    if (stationCode == null) return null;
    for (final z in Lookups.zones) {
      for (final d in z.divisions) {
        if (d.stations.any((s) => s.sc == stationCode)) {
          return (zc: z.zc, dc: d.dc);
        }
      }
    }
    return null;
  }

  /// Zone of division [divisionCode], when only one zone has it (division
  /// codes repeat across zones, e.g. NGP in CR and SECR — Annex A).
  static String? _zoneOfDivision(String? divisionCode) {
    if (divisionCode == null) return null;
    final zones = [
      for (final z in Lookups.zones)
        if (z.divisions.any((d) => d.dc == divisionCode)) z.zc,
    ];
    return zones.length == 1 ? zones.single : null;
  }

  /// No limit (signed out, or jurisdiction not known).
  static const all = Jurisdiction();

  /// From the login / A09 `jurisdiction` lists (first value of each level),
  /// keeping only the levels the [role] is tied to. Each level is read from
  /// its own list — never by position — so a reply with only `stations`
  /// does not turn the station code into a zone.
  factory Jurisdiction.forUser(
    UserRole role, {
    List<String> zones = const [],
    List<String> divisions = const [],
    List<String> stations = const [],
  }) {
    final levels = switch (role) {
      UserRole.headQuarter => 1,
      UserRole.division || UserRole.guest => 2,
      UserRole.station => 3,
    };
    return Jurisdiction(
      zc: zones.firstOrNull,
      dc: levels >= 2 ? divisions.firstOrNull : null,
      sc: levels >= 3 ? stations.firstOrNull : null,
    );
  }

  bool get isRestricted => _zc != null || _dc != null || _sc != null;

  /// Zones the user can pick.
  List<Zone> get zones =>
      Lookups.zones.where((z) => zc == null || z.zc == zc).toList();

  /// Divisions the user can pick, within [zone] (null = all allowed zones).
  List<Division> divisionsIn(Zone? zone) => [
    for (final z in zone == null ? zones : [zone])
      for (final d in z.divisions)
        if (dc == null || d.dc == dc) d,
  ];

  /// Stations the user can pick, within [division] (null = all allowed).
  List<Station> stationsIn(Division? division, {Zone? zone}) => [
    for (final d in division == null ? divisionsIn(zone) : [division])
      for (final s in d.stations)
        if (sc == null || s.sc == sc) s,
  ];

  /// Whether data of station [stationCode] may be shown to the user.
  bool allowsStation(String stationCode) =>
      !isRestricted || stationsIn(null).any((s) => s.sc == stationCode);

  /// The widest filter the user may search with.
  LocationFilter get filter => LocationFilter(zc: zc, dc: dc, sc: sc);

  /// The signed-in user's jurisdiction; rebuilds when it changes.
  static Jurisdiction of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<JurisdictionScope>()
          ?.jurisdiction ??
      all;

  /// Same as [of] without listening (use in callbacks).
  static Jurisdiction read(BuildContext context) =>
      context
          .getInheritedWidgetOfExactType<JurisdictionScope>()
          ?.jurisdiction ??
      all;

  @override
  bool operator ==(Object other) =>
      other is Jurisdiction &&
      other._zc == _zc &&
      other._dc == _dc &&
      other._sc == _sc;

  @override
  int get hashCode => Object.hash(_zc, _dc, _sc);
}

/// Makes the signed-in user's [Jurisdiction] available to every screen
/// (set up in `App`).
class JurisdictionScope extends InheritedWidget {
  final Jurisdiction jurisdiction;

  const JurisdictionScope({
    super.key,
    required this.jurisdiction,
    required super.child,
  });

  @override
  bool updateShouldNotify(JurisdictionScope oldWidget) =>
      oldWidget.jurisdiction != jurisdiction;
}
