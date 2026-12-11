class LoginRequestModel {
  final String userId;
  final String password;
  final String deviceId;
  final String platform;
  final String deviceKey;
  final String model;

  const LoginRequestModel({
    required this.userId,
    required this.password,
    required this.deviceId,
    required this.platform,
    required this.deviceKey,
    required this.model,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'password': password,
      'deviceKey': deviceKey,
      'deviceId': deviceId,
      'platform': platform,
      'model': model,
    };
  }
}
