import '../../../../core/auth/user_role.dart';
import '../../../../core/utils/date_formats.dart';
import '../../domain/entities/admin_user.dart';

/// L01 / L03 — ManagedUser: the User object (`userId`, `name`, `designation`,
/// `role`, `jurisdiction`) plus `mobile`, `email`, `status`,
/// `desktopRegistered`, `mobileDevice`, `lastSignIn`.
///
/// Fields the app needs that are not in the API document are sent as extra
/// optional fields: `nominatedForFailureEntry`, and for Guest users
/// `organisation` and `validUntil` ("YYYY-MM-DD").
class AdminUserModel extends AdminUser {
  const AdminUserModel({
    required super.userId,
    required super.name,
    required super.role,
    required super.designation,
    required super.mobile,
    required super.email,
    required super.zc,
    super.dc,
    super.sc,
    super.status,
    super.deviceLinked,
    super.desktopRegistered,
    super.mobileDevice,
    super.lastSignIn,
    super.nominatedForFailureEntry,
    super.organisation,
    super.validUntil,
  });

  factory AdminUserModel.fromJson(Map<String, dynamic> json) {
    final place = json['jurisdiction'] as Map<String, dynamic>? ?? const {};
    String? first(String key) {
      final list = place[key] as List? ?? const [];
      return list.isEmpty ? null : list.first as String;
    }

    final mobileDevice = json['mobileDevice'] as String?;
    return AdminUserModel(
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      role: UserRole.fromCode(json['role']),
      designation: json['designation'] ?? '',
      mobile: json['mobile'] ?? '',
      email: json['email'] ?? '',
      zc: first('zones') ?? '',
      dc: first('divisions'),
      sc: first('stations'),
      status: _statusFromCode(json['status']),
      deviceLinked: mobileDevice != null,
      desktopRegistered: json['desktopRegistered'] ?? false,
      mobileDevice: mobileDevice,
      lastSignIn: DateFormats.parseApi(json['lastSignIn']),
      nominatedForFailureEntry: json['nominatedForFailureEntry'] ?? false,
      organisation: json['organisation'],
      validUntil: json['validUntil'] is String ? DateTime.tryParse(json['validUntil']) : null,
    );
  }

  /// Reads the L01 list.
  static List<AdminUserModel> listFromJson(dynamic data) =>
      (data as List).map((e) => AdminUserModel.fromJson(e)).toList();

  /// Body of POST /admin/users and PUT /admin/users/{userId}.
  static Map<String, dynamic> toJson(AdminUser u) => {
        'userId': u.userId,
        'name': u.name,
        'designation': u.designation,
        'role': roleCode(u.role),
        'jurisdiction': {
          'zones': [u.zc],
          'divisions': [if (u.dc != null) u.dc],
          'stations': [if (u.sc != null) u.sc],
        },
        // The list may return the mobile masked ("90xxxxxx10"); never send
        // a masked number back, so the server keeps the stored one.
        if (!u.mobile.toLowerCase().contains('x')) 'mobile': u.mobile,
        'email': u.email.trim().isEmpty ? null : u.email.trim(),
        'status': statusCode(u.status),
        // Extra fields, not in the API document (see class doc).
        'nominatedForFailureEntry': u.nominatedForFailureEntry,
        if (u.role == UserRole.guest) ...{
          'organisation': u.organisation,
          'validUntil': u.validUntil == null ? null : _day(u.validUntil!),
        },
      };

  /// API role code: HQ, DIVISION, STATION, GUEST.
  static String roleCode(UserRole role) => switch (role) {
        UserRole.headQuarter => 'HQ',
        UserRole.division => 'DIVISION',
        UserRole.station => 'STATION',
        UserRole.guest => 'GUEST',
      };

  /// API status code: NOT_ACTIVATED, ACTIVE, DEVICE_PENDING, LOCKED, DISABLED.
  static String statusCode(UserStatus status) => switch (status) {
        UserStatus.notActivated => 'NOT_ACTIVATED',
        UserStatus.active => 'ACTIVE',
        UserStatus.devicePending => 'DEVICE_PENDING',
        UserStatus.locked => 'LOCKED',
        UserStatus.disabled => 'DISABLED',
      };

  static UserStatus _statusFromCode(Object? code) => switch (code) {
        'ACTIVE' => UserStatus.active,
        'DEVICE_PENDING' => UserStatus.devicePending,
        'LOCKED' => UserStatus.locked,
        'DISABLED' => UserStatus.disabled,
        _ => UserStatus.notActivated,
      };

  static String _day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Mock reply of GET /admin/users, in the same shape as the API document.
  static List<AdminUserModel> mock() => listFromJson(const <Map<String, dynamic>>[
        {
          'userId': 'esm.bmu.1', 'name': 'V. Yadav', 'designation': 'ESM', 'role': 'STATION',
          'jurisdiction': {'zones': ['NCR'], 'divisions': ['PYRJ'], 'stations': ['BMU']},
          'mobile': '9600000032', 'email': 'esm.bmu@example.com', 'status': 'DEVICE_PENDING',
          'desktopRegistered': false, 'mobileDevice': null, 'lastSignIn': '2026-11-30T10:12:00+05:30',
        },
        {
          'userId': 'sse.sig.pryj', 'name': 'R. Kumar', 'designation': 'SSE/Sig', 'role': 'STATION',
          'jurisdiction': {'zones': ['NCR'], 'divisions': ['PYRJ'], 'stations': ['PRYJ']},
          'mobile': '9700000010', 'email': 'sse.pryj@example.com', 'status': 'ACTIVE',
          'desktopRegistered': true, 'mobileDevice': 'Android · ...41AF', 'lastSignIn': '2026-12-02T08:45:00+05:30',
          'nominatedForFailureEntry': true,
        },
        {
          'userId': 'esm.pryj.1', 'name': 'A. Singh', 'designation': 'ESM', 'role': 'STATION',
          'jurisdiction': {'zones': ['NCR'], 'divisions': ['PYRJ'], 'stations': ['PRYJ']},
          'mobile': '9900000077', 'email': 'esm.pryj@example.com', 'status': 'ACTIVE',
          'desktopRegistered': false, 'mobileDevice': 'Android · ...7C12', 'lastSignIn': '2026-12-01T19:20:00+05:30',
        },
        {
          'userId': 'esm.mja.2', 'name': 'P. Singh', 'designation': 'ESM', 'role': 'STATION',
          'jurisdiction': {'zones': ['NCR'], 'divisions': ['PYRJ'], 'stations': ['MJA']},
          'mobile': '9500000018', 'email': null, 'status': 'NOT_ACTIVATED',
          'desktopRegistered': false, 'mobileDevice': null, 'lastSignIn': null,
        },
        {
          'userId': 'je.sig.mja', 'name': 'S. Patel', 'designation': 'JE/Sig', 'role': 'STATION',
          'jurisdiction': {'zones': ['NCR'], 'divisions': ['PYRJ'], 'stations': ['MJA']},
          'mobile': '9500000008', 'email': 'je.mja@example.com', 'status': 'ACTIVE',
          'desktopRegistered': true, 'mobileDevice': 'iOS · ...02B9', 'lastSignIn': '2026-12-01T09:05:00+05:30',
        },
        {
          'userId': 'dste.pyrj', 'name': 'K. Rao', 'designation': 'DSTE', 'role': 'DIVISION',
          'jurisdiction': {'zones': ['NCR'], 'divisions': ['PYRJ'], 'stations': []},
          'mobile': '9800000045', 'email': 'dste.pyrj@example.com', 'status': 'ACTIVE',
          'desktopRegistered': true, 'mobileDevice': 'Android · ...9D30', 'lastSignIn': '2026-12-02T07:58:00+05:30',
        },
        {
          'userId': 'cste.ncr', 'name': 'S. Verma', 'designation': 'CSTE', 'role': 'HQ',
          'jurisdiction': {'zones': ['NCR'], 'divisions': [], 'stations': []},
          'mobile': '9800000021', 'email': 'cste.ncr@example.com', 'status': 'ACTIVE',
          'desktopRegistered': true, 'mobileDevice': 'iOS · ...6E14', 'lastSignIn': '2026-12-02T09:30:00+05:30',
        },
        {
          'userId': 'guest.rdso', 'name': 'Visitor', 'designation': 'Viewer', 'role': 'GUEST',
          'jurisdiction': {'zones': ['NCR'], 'divisions': ['PYRJ'], 'stations': []},
          'mobile': '9400000090', 'email': 'visitor@rdso.example.com', 'status': 'DISABLED',
          'desktopRegistered': false, 'mobileDevice': null, 'lastSignIn': '2026-11-10T11:00:00+05:30',
          'organisation': 'RDSO', 'validUntil': null,
        },
        {
          'userId': 'esm.lko.1', 'name': 'P. Mishra', 'designation': 'ESM', 'role': 'STATION',
          'jurisdiction': {'zones': ['NR'], 'divisions': ['LKO'], 'stations': ['LKO']},
          'mobile': '9300000011', 'email': 'esm.lko@example.com', 'status': 'ACTIVE',
          'desktopRegistered': false, 'mobileDevice': 'Android · ...55A0', 'lastSignIn': '2026-12-01T14:10:00+05:30',
        },
        {
          'userId': 'esm.bbk.1', 'name': 'M. Ali', 'designation': 'ESM', 'role': 'STATION',
          'jurisdiction': {'zones': ['NR'], 'divisions': ['LKO'], 'stations': ['BBK']},
          'mobile': '9300000027', 'email': null, 'status': 'LOCKED',
          'desktopRegistered': false, 'mobileDevice': 'Android · ...18FC', 'lastSignIn': '2026-11-28T16:40:00+05:30',
        },
      ]);
}
