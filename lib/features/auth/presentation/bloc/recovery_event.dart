part of 'recovery_bloc.dart';

sealed class RecoveryEvent extends Equatable {
  const RecoveryEvent();

  @override
  List<Object?> get props => [];
}

/// First sign-in: the reset token from the sign-in reply (A01 / A03), so the
/// page opens at the new password step.
final class RecoveryResetTokenProvided extends RecoveryEvent {
  final String resetToken;
  const RecoveryResetTokenProvided(this.resetToken);

  @override
  List<Object?> get props => [resetToken];
}

/// "Send OTP" (A02): forgot password (user ID) or forgot user ID (mobile).
final class RecoveryOtpRequested extends RecoveryEvent {
  final OtpRequestModel request;
  const RecoveryOtpRequested(this.request);

  @override
  List<Object?> get props => [request.purpose, request.userId, request.mobile];
}

/// "Resend OTP" (A12).
final class RecoveryOtpResendRequested extends RecoveryEvent {
  const RecoveryOtpResendRequested();
}

/// "Verify OTP" (A03).
final class RecoveryOtpSubmitted extends RecoveryEvent {
  final String otp;
  const RecoveryOtpSubmitted(this.otp);

  @override
  List<Object?> get props => [otp];
}

/// "Reset password" (A11) with the reset token kept in the state.
final class RecoveryPasswordSubmitted extends RecoveryEvent {
  final String newPassword;
  const RecoveryPasswordSubmitted(this.newPassword);

  @override
  List<Object?> get props => [newPassword];
}
