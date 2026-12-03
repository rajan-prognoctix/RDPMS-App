import '../../../../core/error/exceptions.dart';
import 'user_data.dart';

/// Reply of A01 sign in, A03 verify OTP and A05 auto sign-in. Which fields
/// are set depends on the case:
/// - known phone / OTP accepted: [session] (+ [deviceKey] after an OTP)
/// - new phone: [otpRequired], [otpReference], [sentTo]
/// - first sign-in: [mustChangePassword], [resetToken]
/// - forgot password OTP accepted: [resetToken]
/// - forgot user ID OTP accepted: [userIdSentTo]
class LoginResponseModel {
  final SessionModel? session;
  final bool otpRequired;
  final String? otpReference;
  final String? sentTo;
  final bool mustChangePassword;
  final String? resetToken;
  final String? deviceKey;
  final String? userIdSentTo;

  const LoginResponseModel({
    this.session,
    this.otpRequired = false,
    this.otpReference,
    this.sentTo,
    this.mustChangePassword = false,
    this.resetToken,
    this.deviceKey,
    this.userIdSentTo,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      session: json['session'] != null
          ? SessionModel.fromJson(json['session'])
          : null,
      otpRequired: json['otpRequired'] ?? false,
      otpReference: json['otpReference'],
      sentTo: json['sentTo'],
      mustChangePassword: json['mustChangePassword'] ?? false,
      resetToken: json['resetToken'],
      deviceKey: json['deviceKey'],
      userIdSentTo: json['userIdSentTo'],
    );
  }

  // ---------------------------------------------------------------------------
  // Mock data (backend not deployed). Password for all users: Test@123,
  // OTP: 123456.
  //
  // | User ID  | Role     | Sees |
  // |----------|----------|------|
  // | HQ001    | HQ       | monitor, reports, Admin (zone users) — no control |
  // | DIV001   | DIVISION | monitor, reports, Admin (division users) — no control |
  // | EMP001   | STATION  | monitor, reports, Ack / feedback / maintenance mode |
  // | SSE001   | STATION  | as EMP001 + PT / F review (designation SSE/Sig) |
  // | GUEST001 | GUEST    | live monitoring only |
  // ---------------------------------------------------------------------------

  static const mockPassword = 'Test@123';
  static const mockOtp = '123456';

  static const mockUsers = <Map<String, dynamic>>[
    {
      'userId': 'HQ001',
      'name': 'S. Verma',
      'designation': 'CSTE',
      'role': 'HQ',
      'jurisdiction': {
        'zones': ['NCR'],
        'divisions': [],
        'stations': [],
      },
      'mobile': '9876500001',
      'email': 'cste.ncr@example.com',
    },
    {
      'userId': 'DIV001',
      'name': 'M. Gupta',
      'designation': 'Sr. DSTE',
      'role': 'DIVISION',
      'jurisdiction': {
        'zones': ['NCR'],
        'divisions': ['PYRJ'],
        'stations': [],
      },
      'mobile': '9876500002',
      'email': 'sr.dste.pyrj@example.com',
    },
    {
      'userId': 'EMP001',
      'name': 'John Doe',
      'designation': 'ESM',
      'role': 'STATION',
      'jurisdiction': {
        'zones': ['NCR'],
        'divisions': ['PYRJ'],
        'stations': ['PRYJ'],
      },
      'mobile': '9876543210',
      'email': 'john@example.com',
    },
    {
      'userId': 'SSE001',
      'name': 'R. K. Tiwari',
      'designation': 'SSE/Sig',
      'role': 'STATION',
      'jurisdiction': {
        'zones': ['NCR'],
        'divisions': ['PYRJ'],
        'stations': ['PRYJ'],
      },
      'mobile': '9876500003',
      'email': 'sse.prym@example.com',
    },
    {
      'userId': 'GUEST001',
      'name': 'Guest Viewer',
      'designation': 'Viewer',
      'role': 'GUEST',
      'jurisdiction': {
        'zones': ['NCR'],
        'divisions': ['PYRJ'],
        'stations': [],
      },
      'mobile': '9876500004',
      'email': 'guest@example.com',
    },
  ];

  /// Mock user with this id (not case-sensitive), or null.
  static Map<String, dynamic>? mockUser(String userId) {
    final id = userId.trim().toUpperCase();
    for (final user in mockUsers) {
      if (user['userId'] == id) return user;
    }
    return null;
  }

  /// "9876543210" → "98xxxxxx10".
  static String maskMobile(String mobile) => mobile.length < 4
      ? mobile
      : '${mobile.substring(0, 2)}${'x' * (mobile.length - 4)}${mobile.substring(mobile.length - 2)}';

  static Map<String, dynamic> _mockSession(Map<String, dynamic> user) => {
    'token': 'mock-token-${user['userId']}',
    'user': user,
  };

  /// Mock A01: wrong pair → 401; known phone → session; new phone → OTP.
  factory LoginResponseModel.mockLogin({
    required String userId,
    required String password,
    String? deviceKey,
  }) {
    final user = mockUser(userId);
    if (user == null || password != mockPassword) {
      throw const ServerException(
        'User ID or password is not correct',
        statusCode: 401,
      );
    }
    if (deviceKey == 'dk-${user['userId']}') {
      return LoginResponseModel.fromJson({'session': _mockSession(user)});
    }
    return LoginResponseModel.fromJson({
      'otpRequired': true,
      'otpReference': 'otp-login-${user['userId']}',
      'sentTo': maskMobile(user['mobile']),
    });
  }

  /// Mock A03: the reply depends on why the OTP was sent (see the
  /// references made in [mockLogin] and `OtpResponseModel.mockRequest`).
  factory LoginResponseModel.mockVerify({
    required String otpReference,
    required String otp,
  }) {
    if (otp != mockOtp) {
      throw const ServerException('OTP is not correct', statusCode: 400);
    }
    final parts = otpReference.split('-'); // otp-<purpose>-<value>
    final value = parts.length > 2 ? parts.sublist(2).join('-') : '';
    switch (parts.length > 1 ? parts[1] : '') {
      case 'login':
        return LoginResponseModel.fromJson({
          'session': _mockSession(mockUser(value) ?? mockUsers[2]),
          'deviceKey': 'dk-$value',
        });
      case 'reset':
        return LoginResponseModel.fromJson({'resetToken': 'reset-$value'});
      default:
        return LoginResponseModel.fromJson({'userIdSentTo': maskMobile(value)});
    }
  }

  /// Mock A05: a device key from [mockVerify] signs in its user.
  factory LoginResponseModel.mockAutoLogin({required String deviceKey}) {
    final user = mockUser(deviceKey.replaceFirst('dk-', ''));
    if (user == null) {
      throw const ServerException('Please sign in again', statusCode: 401);
    }
    return LoginResponseModel.fromJson({'session': _mockSession(user)});
  }
}

/// `{ "token": "...", "user": { ...User } }`
class SessionModel {
  final String token;
  final UserData user;

  const SessionModel({required this.token, required this.user});

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      token: json['token'] ?? '',
      user: UserData.fromJson(json['user'] ?? {}),
    );
  }
}
