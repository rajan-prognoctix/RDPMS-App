/// The User object returned in a session and by A09 (GET /me).
class UserData {
  final String? userId;
  final String? name;
  final String? designation;

  /// HQ, DIVISION, STATION or GUEST.
  final String? role;

  /// Zones / divisions / stations the user is responsible for.
  final UserJurisdiction? jurisdictionCodes;

  /// Not in the A09 User object (only in the admin user list); shown on the
  /// profile when the server sends them.
  final String? mobile;
  final String? email;

  const UserData({
    this.userId,
    this.name,
    this.designation,
    this.role,
    this.jurisdictionCodes,
    this.mobile,
    this.email,
  });

  /// Jurisdiction as text, e.g. "NCR / PYRJ / PRYJ".
  String? get jurisdiction => jurisdictionCodes?.text;

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      // A09 (GET /me) sends the sign-in ID as `username` and `userId` as the
      // database number; the session's User object sends `userId` as text.
      userId: (json['username'] ?? json['userId'])?.toString(),
      name: json['name'],
      designation: json['designation'],
      role: json['role'],
      jurisdictionCodes: json['jurisdiction'] is Map<String, dynamic>
          ? UserJurisdiction.fromJson(json['jurisdiction'])
          : null,
      mobile: json['mobile'],
      email: json['email'],
    );
  }

  /// Saved on the device after sign-in (never a password).
  Map<String, dynamic> toJson() => {
    'userId': userId,
    'name': name,
    'designation': designation,
    'role': role,
    'jurisdiction': jurisdictionCodes?.toJson(),
    'mobile': mobile,
    'email': email,
  };
}

/// `{ "zones": [...], "divisions": [...], "stations": [...] }`
class UserJurisdiction {
  final List<String> zones;
  final List<String> divisions;
  final List<String> stations;

  const UserJurisdiction({
    this.zones = const [],
    this.divisions = const [],
    this.stations = const [],
  });

  /// "NCR / PYRJ / PRYJ" (first value of each level).
  String get text => [
    if (zones.isNotEmpty) zones.first,
    if (divisions.isNotEmpty) divisions.first,
    if (stations.isNotEmpty) stations.first,
  ].join(' / ');

  factory UserJurisdiction.fromJson(Map<String, dynamic> json) {
    List<String> list(String key) => (json[key] as List? ?? []).cast<String>();
    return UserJurisdiction(
      zones: list('zones'),
      divisions: list('divisions'),
      stations: list('stations'),
    );
  }

  Map<String, dynamic> toJson() => {
    'zones': zones,
    'divisions': divisions,
    'stations': stations,
  };
}
