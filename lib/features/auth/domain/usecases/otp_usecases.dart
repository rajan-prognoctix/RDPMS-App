import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../data/models/login_response_model.dart';
import '../../data/models/otp_models.dart';
import '../repositories/auth_repository.dart';

/// A02 — OTP for forgot password / forgot user ID.
class RequestOtp implements UseCase<OtpResponseModel, OtpRequestModel> {
  final AuthRepository repository;
  RequestOtp(this.repository);

  @override
  Future<Either<Failure, OtpResponseModel>> call(OtpRequestModel params) =>
      repository.requestOtp(params);
}

/// A03 — verify an OTP (sign-in, forgot password, forgot user ID).
class VerifyOtp implements UseCase<LoginResponseModel, OtpVerifyRequestModel> {
  final AuthRepository repository;
  VerifyOtp(this.repository);

  @override
  Future<Either<Failure, LoginResponseModel>> call(
    OtpVerifyRequestModel params,
  ) => repository.verifyOtp(params);
}

/// A12 — send the same OTP again.
class ResendOtp implements UseCase<OtpResponseModel, ResendOtpParams> {
  final AuthRepository repository;
  ResendOtp(this.repository);

  @override
  Future<Either<Failure, OtpResponseModel>> call(ResendOtpParams params) =>
      repository.resendOtp(
        otpReference: params.otpReference,
        sentTo: params.sentTo,
      );
}

class ResendOtpParams extends Equatable {
  final String otpReference;
  final String sentTo;
  const ResendOtpParams({required this.otpReference, required this.sentTo});

  @override
  List<Object?> get props => [otpReference, sentTo];
}

/// A11 — set a new password (first sign-in, forgot password).
class SetPassword implements UseCase<Unit, SetPasswordRequestModel> {
  final AuthRepository repository;
  SetPassword(this.repository);

  @override
  Future<Either<Failure, Unit>> call(SetPasswordRequestModel params) =>
      repository.setPassword(params);
}
