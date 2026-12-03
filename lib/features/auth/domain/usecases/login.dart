import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../data/models/login_response_model.dart';
import '../repositories/auth_repository.dart';

/// A01 — sign in with user ID + password. The reply says whether the user is
/// signed in (known phone), needs an OTP (new phone) or must set a password.
class Login implements UseCase<LoginResponseModel, LoginParams> {
  final AuthRepository repository;
  Login(this.repository);

  @override
  Future<Either<Failure, LoginResponseModel>> call(LoginParams params) =>
      repository.login(userId: params.userId, password: params.password);
}

class LoginParams extends Equatable {
  final String userId;
  final String password;
  const LoginParams({required this.userId, required this.password});

  @override
  List<Object?> get props => [userId, password];
}
