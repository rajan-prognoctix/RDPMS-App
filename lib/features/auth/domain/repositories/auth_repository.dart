import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/login_response_model.dart';
import '../../data/models/otp_models.dart';
import '../entities/user.dart';

/// Contract implemented in the data layer.
abstract class AuthRepository {
  /// A01 — sign in. When the reply has a session, it is saved.
  Future<Either<Failure, LoginResponseModel>> login({
    required String userId,
    required String password,
  });

  /// A03 — verify OTP. When the reply has a session, it is saved.
  Future<Either<Failure, LoginResponseModel>> verifyOtp(
    OtpVerifyRequestModel request,
  );

  /// A02 — OTP for forgot password / forgot user ID.
  Future<Either<Failure, OtpResponseModel>> requestOtp(OtpRequestModel request);

  /// A12 — send the OTP again.
  Future<Either<Failure, OtpResponseModel>> resendOtp({
    required String otpReference,
    required String sentTo,
  });

  /// A11 — set a new password with the reset token.
  Future<Either<Failure, Unit>> setPassword(SetPasswordRequestModel request);

  /// A05 — sign in again on this known phone (app start).
  Future<Either<Failure, User>> autoLogin();

  /// The user saved at the last sign-in, or null if nobody is signed in.
  Future<Either<Failure, User?>> getCurrentUser();

  /// A09 — reload the signed-in user's profile and role from the server.
  Future<Either<Failure, User>> refreshCurrentUser();

  /// A06 — sign out (also stops push alerts to this phone).
  Future<Either<Failure, Unit>> logout();

  /// A10 — change the signed-in user's password.
  Future<Either<Failure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// F01 + FCM addendum (POST /register/fcm_token) — register this phone's
  /// saved FCM token for push alerts. Also done after every sign-in.
  Future<Either<Failure, Unit>> registerPushToken();

  /// FCM addendum — send the new Firebase token after it was refreshed.
  Future<Either<Failure, Unit>> updatePushToken(String token);
}
