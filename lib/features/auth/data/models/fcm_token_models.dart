/// Reply of the FCM token APIs (addendum of the API document):
/// `{ "success": true, "message": "...", "data": { "fcm_token": "...", "isRegistered": true } }`
class FcmTokenResponseModel {
  final bool success;
  final String message;
  final String? fcmToken;
  final bool isRegistered;

  const FcmTokenResponseModel({
    required this.success,
    required this.message,
    this.fcmToken,
    this.isRegistered = false,
  });

  factory FcmTokenResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    return FcmTokenResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      fcmToken: data['fcm_token'],
      isRegistered: data['isRegistered'] ?? false,
    );
  }

  /// Mock reply of POST /register/fcm_token.
  factory FcmTokenResponseModel.mockRegistered(String token) =>
      FcmTokenResponseModel.fromJson({
        'success': true,
        'message': 'FCM token registered successfully',
        'data': {'fcm_token': token, 'isRegistered': true},
      });

  /// Mock reply of PUT /update/fcm_token.
  factory FcmTokenResponseModel.mockUpdated(String token) =>
      FcmTokenResponseModel.fromJson({
        'success': true,
        'message': 'New FCM token registered successfully',
        'data': {'fcm_token': token, 'isRegistered': true},
      });

  /// Mock reply of PUT /deactivate/fcm_token.
  factory FcmTokenResponseModel.mockDeactivated(String token) =>
      FcmTokenResponseModel.fromJson({
        'success': true,
        'message': 'FCM token deactivated successfully',
        'data': {'fcm_token': token, 'isRegistered': false},
      });
}
