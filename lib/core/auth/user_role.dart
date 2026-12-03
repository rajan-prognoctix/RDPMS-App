/// User levels and what each one may do (§11.6, Annex E §1, Annex D §5–§7).
///
/// The spec defines four levels only. "Admin" in the spec (Annex D §17, §19,
/// Annex E §13) is not a separate level: it is the Admin page, used by Head
/// Quarter and Division users because they "assign users" (§11.6).
///
/// - Head Quarter / Division: assign users (Admin page), monitor, reports — no
///   control functions.
/// - Station: acknowledge, monitor, reports, control functions (T/PT/F/M feedback,
///   remarks, maintenance mode) — cannot assign users.
/// - Guest: limited monitoring only (live pages, no reports, no actions).
enum UserRole {
  headQuarter('Head Quarter'),
  division('Division'),
  station('Station'),
  guest('Guest');

  const UserRole(this.label);
  final String label;

  /// Maps the API `role` text ("Head Quarter", "HQ", "Division Level",
  /// "Station Level", "Guest"…) to a role. An old "Admin" role is treated as
  /// [headQuarter]. Unknown or missing → [guest] (least access).
  static UserRole fromCode(String? code) {
    final c = (code ?? '').trim().toLowerCase();
    if (c.startsWith('head') || c == 'hq' || c.startsWith('admin')) {
      return UserRole.headQuarter;
    }
    if (c.startsWith('div')) return UserRole.division;
    if (c.startsWith('station') || c.startsWith('stn')) return UserRole.station;
    return UserRole.guest;
  }

  /// Roles a person can pick when signing up as a new user.
  static const selfSignUp = [headQuarter, division, station, guest];

  /// Admin page: users (create, edit, disable, approve device), §17
  /// configuration, audit log.
  bool get canOpenAdmin => this == UserRole.headQuarter || this == UserRole.division;

  /// Acknowledge alerts, T/PT/F/M feedback, remarks, maintenance mode.
  bool get canControl => this == UserRole.station;

  /// See the Maintenance mode tab. Head Quarter and Division see the active
  /// maintenance modes read-only ("monitor … but lack control functions",
  /// §11.6); only [canControl] users activate or clear them.
  bool get canViewMaintenance => this != UserRole.guest;

  /// JE/SSE: Station-level users whose designation is JE, SE or SSE
  /// (e.g. "JE/Sig", "SSE/Sig"). They give the final feedback on PT / F
  /// alerts (Annex D §6–7). The spec ties this to the designation, not a level.
  static bool isFeedbackReviewer(UserRole role, String? designation) {
    if (role != UserRole.station) return false;
    final first = (designation ?? '').trim().toUpperCase().split(RegExp(r'[\s/().,-]+')).first;
    return first == 'JE' || first == 'SE' || first == 'SSE';
  }

  /// History / summary tabs, Asset, Performance.
  bool get canViewReports => this != UserRole.guest;

  /// "Actual Failure entry" on Performance (Annex E §12 — staff nominated by
  /// the Zonal Railway; the backend should narrow this to nominated users).
  bool get canEnterActualFailures => this != UserRole.guest;
}
