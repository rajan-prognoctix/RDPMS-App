import 'login_response_model.dart';

/// Why an OTP is requested with A02.
enum OtpPurpose {
  resetPassword('RESET_PASSWORD'),
  forgotUserId('FORGOT_USER_ID');

  const OtpPurpose(this.code);
  final String code;
}

/// A02 — request OTP for forgot password ([userId]) or forgot user ID
/// ([mobile]) (POST /auth/otp/request).
class OtpRequestModel {
  final OtpPurpose purpose;
  final String? userId;
  final String? mobile;

  const OtpRequestModel.resetPassword({required String this.userId})
    : purpose = OtpPurpose.resetPassword,
      mobile = null;

  const OtpRequestModel.forgotUserId({required String this.mobile})
    : purpose = OtpPurpose.forgotUserId,
      userId = null;

  Map<String, dynamic> toJson() => {
    'purpose': purpose.code,
    if (userId != null) 'userId': userId,
    if (mobile != null) 'mobile': mobile,
  };
}

/// A03 — verify OTP (POST /auth/otp/verify).
class OtpVerifyRequestModel {
  final String otpReference;
  final String otp;

  const OtpVerifyRequestModel({required this.otpReference, required this.otp});

  Map<String, dynamic> toJson() => {'otpReference': otpReference, 'otp': otp};
}

/// Reply of A02 request OTP and A12 resend OTP.
class OtpResponseModel {
  final String otpReference;

  /// Masked mobile the OTP went to, e.g. "90xxxxxx10".
  final String sentTo;

  const OtpResponseModel({required this.otpReference, required this.sentTo});

  factory OtpResponseModel.fromJson(Map<String, dynamic> json) {
    return OtpResponseModel(
      otpReference: json['otpReference'] ?? '',
      sentTo: json['sentTo'] ?? '',
    );
  }

  /// Mock A02. The server replies the same whether or not the account exists.
  factory OtpResponseModel.mockRequest(OtpRequestModel request) {
    if (request.purpose == OtpPurpose.resetPassword) {
      final user = LoginResponseModel.mockUser(request.userId ?? '');
      return OtpResponseModel.fromJson({
        'otpReference': 'otp-reset-${request.userId?.trim().toUpperCase()}',
        'sentTo': LoginResponseModel.maskMobile(
          user?['mobile'] ?? '9800000021',
        ),
      });
    }
    return OtpResponseModel.fromJson({
      'otpReference': 'otp-userid-${request.mobile}',
      'sentTo': LoginResponseModel.maskMobile(request.mobile ?? ''),
    });
  }

  /// Mock A12: same reference, OTP sent again.
  factory OtpResponseModel.mockResend({
    required String otpReference,
    required String sentTo,
  }) => OtpResponseModel.fromJson({
    'otpReference': otpReference,
    'sentTo': sentTo,
  });
}

/// A11 — set password after first sign-in or forgot password
/// (POST /auth/password/set).
class SetPasswordRequestModel {
  final String resetToken;
  final String newPassword;

  const SetPasswordRequestModel({
    required this.resetToken,
    required this.newPassword,
  });

  Map<String, dynamic> toJson() => {
    'resetToken': resetToken,
    'newPassword': newPassword,
  };
}

/// A10 — change own password (POST /me/password).
class ChangePasswordRequestModel {
  final String oldPassword;
  final String newPassword;

  const ChangePasswordRequestModel({
    required this.oldPassword,
    required this.newPassword,
  });

  Map<String, dynamic> toJson() => {
    'oldPassword': oldPassword,
    'newPassword': newPassword,
  };
}

/// A05 — auto sign-in on a known phone (POST /auth/device/auto-login).
/// The gateway requires `userId` + `deviceKey`; `deviceId` is extra.
class AutoLoginRequestModel {
  final String userId;
  final String deviceId;
  final String deviceKey;

  const AutoLoginRequestModel({
    required this.userId,
    required this.deviceId,
    required this.deviceKey,
  });

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'deviceId': deviceId,
    'deviceKey': deviceKey,
  };
}

/// F01 — register this phone for push alerts (POST /devices/push-token).
class PushTokenRequestModel {
  final String deviceId;
  final String platform;
  final String pushToken;

  const PushTokenRequestModel({
    required this.deviceId,
    required this.platform,
    required this.pushToken,
  });

  Map<String, dynamic> toJson() => {
    'deviceId': deviceId,
    'platform': platform,
    'pushToken': pushToken,
  };
}
