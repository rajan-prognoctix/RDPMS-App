import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// A05 — sign in again on this known phone at app start.
class AutoLogin implements UseCase<User, NoParams> {
  final AuthRepository repository;
  AutoLogin(this.repository);

  @override
  Future<Either<Failure, User>> call(NoParams params) => repository.autoLogin();
}

/// A09 — reload the signed-in user's profile and role.
class RefreshCurrentUser implements UseCase<User, NoParams> {
  final AuthRepository repository;
  RefreshCurrentUser(this.repository);

  @override
  Future<Either<Failure, User>> call(NoParams params) =>
      repository.refreshCurrentUser();
}

/// F01 + FCM addendum — register this phone's FCM token for push alerts
/// (POST /devices/push-token and POST /register/fcm_token).
class RegisterPushToken implements UseCase<Unit, NoParams> {
  final AuthRepository repository;
  RegisterPushToken(this.repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      repository.registerPushToken();
}

/// FCM addendum — send the refreshed Firebase token.
class UpdatePushToken implements UseCase<Unit, String> {
  final AuthRepository repository;
  UpdatePushToken(this.repository);

  @override
  Future<Either<Failure, Unit>> call(String token) =>
      repository.updatePushToken(token);
}
