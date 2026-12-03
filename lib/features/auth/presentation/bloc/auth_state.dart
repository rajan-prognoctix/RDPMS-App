part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class Authenticated extends AuthState {
  final User user;
  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

/// New phone: an OTP was sent to [sentTo]; the OTP page is shown.
final class OtpRequired extends AuthState {
  final String otpReference;
  final String sentTo;

  /// True while the OTP is being checked.
  final bool verifying;

  /// Wrong OTP, expired OTP…
  final String? error;

  const OtpRequired({
    required this.otpReference,
    required this.sentTo,
    this.verifying = false,
    this.error,
  });

  @override
  List<Object?> get props => [otpReference, sentTo, verifying, error];
}

/// First sign-in: the temporary password must be replaced (A11) using
/// [resetToken], then the user signs in again.
final class PasswordChangeRequired extends AuthState {
  final String resetToken;
  const PasswordChangeRequired(this.resetToken);

  @override
  List<Object?> get props => [resetToken];
}

final class Unauthenticated extends AuthState {
  const Unauthenticated();
}

final class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

extension AuthStateUser on AuthState {
  /// The signed-in user, or null.
  User? get currentUser => switch (this) {
    Authenticated(:final user) => user,
    _ => null,
  };

  /// The signed-in user's level; [UserRole.guest] (least access) when unknown.
  UserRole get role => currentUser?.role ?? UserRole.guest;
}
