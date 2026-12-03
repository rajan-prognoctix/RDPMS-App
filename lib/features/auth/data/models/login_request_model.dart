/// A01 / A04 — sign in with user ID + password from the mobile app
/// (POST /auth/login).
class LoginRequestModel {
  final String userId;
  final String password;

  /// This phone's id; with [deviceKey] the server knows the phone (no OTP).
  final String deviceId;

  /// "ANDROID" or "IOS".
  final String platform;

  /// Returned by A03 after the first OTP on this phone; null on a new phone.
  final String? deviceKey;

  const LoginRequestModel({
    required this.userId,
    required this.password,
    required this.deviceId,
    required this.platform,
    this.deviceKey,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'password': password,
      'client': 'MOBILE',
      'deviceId': deviceId,
      'platform': platform,
      if (deviceKey != null) 'deviceKey': deviceKey,
    };
  }
}
