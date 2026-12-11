import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/mock_api.dart';
import '../../../../core/storage/token_storage.dart';
import '../models/fcm_token_models.dart';
import '../models/login_request_model.dart';
import '../models/login_response_model.dart';
import '../models/otp_models.dart';
import '../models/user_data.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponseModel> login(LoginRequestModel request);

  /// A02 — OTP for forgot password / forgot user ID.
  Future<OtpResponseModel> requestOtp(OtpRequestModel request);

  /// A03 — verify OTP.
  Future<LoginResponseModel> verifyOtp(OtpVerifyRequestModel request);

  /// A12 — send the same OTP again.
  Future<OtpResponseModel> resendOtp({
    required String otpReference,
    required String sentTo,
  });

  /// A11 — set password with the reset token.
  Future<void> setPassword(SetPasswordRequestModel request);

  /// A05 — auto sign-in on a known phone.
  Future<LoginResponseModel> autoLogin(AutoLoginRequestModel request);

  /// A09 — my profile and role.
  Future<UserData> getMe();

  /// A10 — change own password.
  Future<void> changePassword(ChangePasswordRequestModel request);

  /// A06 — sign out. [accessToken]: the session's token (already cleared on
  /// the phone when this runs).
  Future<void> logout({String? accessToken});

  /// F01 — register this phone for push alerts.
  Future<void> registerPushToken(PushTokenRequestModel request);

  /// FCM addendum — register this phone's FCM token for the signed-in user
  /// (POST /register/fcm_token). Needed because A01 does not carry the token.
  Future<FcmTokenResponseModel> registerFcmToken(String token);

  /// FCM addendum — new token after Firebase refreshed it.
  Future<FcmTokenResponseModel> updateFcmToken(String newToken);

  /// FCM addendum — stop push alerts to this phone on logout.
  /// [accessToken] as in [logout].
  Future<FcmTokenResponseModel> deactivateFcmToken(
    String token, {
    String? accessToken,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient client;

  /// Only used by the mock replies (to know the signed-in mock user).
  final LocalStorage storage;

  AuthRemoteDataSourceImpl(this.client, this.storage);

  @override
  Future<LoginResponseModel> login(LoginRequestModel request) async {
    final data = await client.post(ApiEndpoints.login, data: request.toJson());
    return LoginResponseModel.fromJson(data);
  }

  @override
  Future<OtpResponseModel> requestOtp(OtpRequestModel request) => callApi(
    api: () async {
      final data = await client.post(
        ApiEndpoints.otpRequest,
        data: request.toJson(),
      );
      return OtpResponseModel.fromJson(data);
    },
    mock: () => OtpResponseModel.mockRequest(request),
  );

  @override
  Future<LoginResponseModel> verifyOtp(OtpVerifyRequestModel request) =>
      callApi(
        api: () async {
          final data = await client.post(
            ApiEndpoints.otpVerify,
            data: request.toJson(),
          );
          return LoginResponseModel.fromJson(data);
        },
        mock: () => LoginResponseModel.mockVerify(
          otpReference: request.otpReference,
          otp: request.otp,
        ),
      );

  @override
  Future<OtpResponseModel> resendOtp({
    required String otpReference,
    required String sentTo,
  }) => callApi(
    api: () async {
      final data = await client.post(
        ApiEndpoints.otpResend,
        data: {'otpReference': otpReference},
      );
      return OtpResponseModel.fromJson(data);
    },
    mock: () =>
        OtpResponseModel.mockResend(otpReference: otpReference, sentTo: sentTo),
  );

  @override
  Future<void> setPassword(SetPasswordRequestModel request) => callApi(
    api: () => client.post(ApiEndpoints.setPassword, data: request.toJson()),
    mock: () {},
  );

  @override
  Future<LoginResponseModel> autoLogin(AutoLoginRequestModel request) =>
      callApi(
        api: () async {
          final data = await client.post(
            ApiEndpoints.deviceAutoLogin,
            data: request.toJson(),
          );
          return LoginResponseModel.fromJson(data);
        },
        mock: () =>
            LoginResponseModel.mockAutoLogin(deviceKey: request.deviceKey),
      );

  @override
  Future<UserData> getMe() => callApi(
    api: () async => UserData.fromJson(await client.get(ApiEndpoints.me)),
    mock: () {
      // Mock token is "mock-token-<userId>".
      final userId = (storage.token ?? '').replaceFirst('mock-token-', '');
      final user = LoginResponseModel.mockUser(userId);
      if (user == null) {
        throw const ServerException('Please sign in again', statusCode: 401);
      }
      return UserData.fromJson(user);
    },
  );

  @override
  Future<void> changePassword(ChangePasswordRequestModel request) => callApi(
    api: () => client.post(ApiEndpoints.changePassword, data: request.toJson()),
    mock: () {
      if (request.oldPassword != LoginResponseModel.mockPassword) {
        throw const ServerException(
          'Current password is incorrect',
          statusCode: 400,
        );
      }
    },
  );

  @override
  Future<void> logout({String? accessToken}) => callApi(
    api: () => client.post(ApiEndpoints.logout, token: accessToken),
    mock: () {},
  );

  @override
  Future<void> registerPushToken(PushTokenRequestModel request) => callApi(
    api: () =>
        client.post(ApiEndpoints.devicePushToken, data: request.toJson()),
    mock: () {},
  );

  @override
  Future<FcmTokenResponseModel> registerFcmToken(String token) => callApi(
    api: () async {
      final data = await client.post(
        ApiEndpoints.registerFcmToken,
        // Key spelled as in the API document addendum.
        data: {'fcm-token': token},
      );
      return FcmTokenResponseModel.fromJson(data);
    },
    mock: () => FcmTokenResponseModel.mockRegistered(token),
  );

  @override
  Future<FcmTokenResponseModel> updateFcmToken(String newToken) => callApi(
    api: () async {
      final data = await client.put(
        ApiEndpoints.updateFcmToken,
        data: {'new_fcm_token': newToken},
      );
      return FcmTokenResponseModel.fromJson(data);
    },
    mock: () => FcmTokenResponseModel.mockUpdated(newToken),
  );

  @override
  Future<FcmTokenResponseModel> deactivateFcmToken(
    String token, {
    String? accessToken,
  }) => callApi(
    api: () async {
      final data = await client.put(
        ApiEndpoints.deactivateFcmToken,
        data: {'fcm_token': token, 'status': false},
        token: accessToken,
      );
      return FcmTokenResponseModel.fromJson(data);
    },
    mock: () => FcmTokenResponseModel.mockDeactivated(token),
  );
}
