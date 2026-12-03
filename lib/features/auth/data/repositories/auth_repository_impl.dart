import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_call.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/login_request_model.dart';
import '../models/login_response_model.dart';
import '../models/otp_models.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  final AuthLocalDataSource local;
  final LocalStorage storage;

  AuthRepositoryImpl({
    required this.remote,
    required this.local,
    required this.storage,
  });

  @override
  Future<Either<Failure, LoginResponseModel>> login({
    required String userId,
    required String password,
  }) => apiCall(() async {
    final response = await remote.login(
      LoginRequestModel(
        userId: userId.trim(),
        password: password,
        deviceId: storage.deviceId,
        platform: storage.platform,
        deviceKey: storage.deviceKey,
      ),
    );
    await _saveSession(response);
    return response;
  });

  @override
  Future<Either<Failure, LoginResponseModel>> verifyOtp(
    OtpVerifyRequestModel request,
  ) => apiCall(() async {
    final response = await remote.verifyOtp(request);
    await _saveSession(response);
    return response;
  });

  @override
  Future<Either<Failure, OtpResponseModel>> requestOtp(
    OtpRequestModel request,
  ) => apiCall(() => remote.requestOtp(request));

  @override
  Future<Either<Failure, OtpResponseModel>> resendOtp({
    required String otpReference,
    required String sentTo,
  }) => apiCall(
    () => remote.resendOtp(otpReference: otpReference, sentTo: sentTo),
  );

  @override
  Future<Either<Failure, Unit>> setPassword(SetPasswordRequestModel request) =>
      apiCall(() async {
        await remote.setPassword(request);
        return unit;
      });

  @override
  Future<Either<Failure, User>> autoLogin() async {
    final deviceKey = storage.deviceKey;
    if (deviceKey == null) {
      return left(const CacheFailure('Please sign in.'));
    }
    return apiCall(() async {
      final response = await remote.autoLogin(
        AutoLoginRequestModel(deviceId: storage.deviceId, deviceKey: deviceKey),
      );
      final session = response.session;
      if (session == null) {
        throw const FormatException('No session in the reply');
      }
      await _saveSession(response);
      return User(data: session.user);
    });
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    final data = local.getCachedUser();
    return right(data == null ? null : User(data: data));
  }

  @override
  Future<Either<Failure, User>> refreshCurrentUser() => apiCall(() async {
    final user = await remote.getMe();
    await local.cacheUser(user);
    return User(data: user);
  });

  @override
  Future<Either<Failure, Unit>> logout() async {
    // The server calls need the current token, so they run first. They can
    // take long (timeouts); if the user signs in again meanwhile, the new
    // session saves a new token and must not be cleared by this late logout.
    final signedOutToken = storage.token;
    try {
      final fcmToken = storage.fcmToken;
      if (fcmToken != null) await remote.deactivateFcmToken(fcmToken);
      await remote.logout();
    } on Exception {
      // Ignore server errors on logout; always clear the local session.
    }
    if (storage.token == signedOutToken) {
      await storage.clearToken();
      await local.clear();
    }
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => apiCall(() async {
    await remote.changePassword(
      ChangePasswordRequestModel(
        oldPassword: currentPassword,
        newPassword: newPassword,
      ),
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> updatePushToken(String token) =>
      apiCall(() async {
        await remote.updateFcmToken(token);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> registerPushToken() async {
    final fcmToken = storage.fcmToken;
    if (fcmToken == null) {
      return left(const CacheFailure('No push token on this phone yet.'));
    }
    return apiCall(() async {
      await _sendPushToken(fcmToken);
      return unit;
    });
  }

  /// F01, then the FCM addendum register call (A01 does not carry the FCM
  /// token, so POST /register/fcm_token is needed).
  Future<void> _sendPushToken(String fcmToken) async {
    await remote.registerPushToken(
      PushTokenRequestModel(
        deviceId: storage.deviceId,
        platform: storage.platform,
        pushToken: fcmToken,
      ),
    );
    await remote.registerFcmToken(fcmToken);
  }

  /// Saves the token, user and device key when [response] starts a session,
  /// then registers this phone for push alerts (F01 + FCM register).
  Future<void> _saveSession(LoginResponseModel response) async {
    final deviceKey = response.deviceKey;
    if (deviceKey != null) await storage.saveDeviceKey(deviceKey);

    final session = response.session;
    if (session == null) return;
    await storage.saveToken(session.token);
    await storage.saveLastSignIn(DateTime.now());
    await local.cacheUser(session.user);

    final fcmToken = storage.fcmToken;
    if (fcmToken == null) return;
    try {
      await _sendPushToken(fcmToken);
    } on Exception {
      // Sign-in still works; the token is sent again on the next sign-in.
    }
  }
}
