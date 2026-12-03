part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Sign in with user ID + password (A01).
final class LoginRequested extends AuthEvent {
  final String userId;
  final String password;
  const LoginRequested({required this.userId, required this.password});

  @override
  List<Object?> get props => [userId, password];
}

/// The OTP typed on the OTP page (A03).
final class OtpSubmitted extends AuthEvent {
  final String otp;
  const OtpSubmitted(this.otp);

  @override
  List<Object?> get props => [otp];
}

/// "Resend OTP" on the OTP page (A12).
final class OtpResendRequested extends AuthEvent {
  const OtpResendRequested();
}

/// App start on a phone that has a session: sign in again (A05).
final class AutoLoginRequested extends AuthEvent {
  const AutoLoginRequested();
}

/// App start: restore the user saved at the last sign-in, then reload it
/// from the server (A09).
final class CurrentUserRequested extends AuthEvent {
  const CurrentUserRequested();
}

final class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}
