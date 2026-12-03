part of 'recovery_bloc.dart';

/// The call [RecoveryState.status] belongs to.
enum RecoveryAction { none, sendOtp, resendOtp, verifyOtp, setPassword }

final class RecoveryState extends Equatable {
  /// Progress of the last [action].
  final BlocStatus status;
  final RecoveryAction action;
  final String? otpReference;

  /// Masked mobile the OTP went to, e.g. "98xxxxxx10".
  final String sentTo;

  /// From the OTP step (forgot password) or the sign-in (first sign-in).
  final String? resetToken;

  /// Forgot user ID: masked mobile the user ID was sent to by SMS.
  final String? userIdSentTo;

  /// Message of the last failed action.
  final String? error;

  const RecoveryState({
    this.status = BlocStatus.initial,
    this.action = RecoveryAction.none,
    this.otpReference,
    this.sentTo = '',
    this.resetToken,
    this.userIdSentTo,
    this.error,
  });

  /// True while a call that shows the button spinner is running
  /// (Resend has no spinner).
  bool get loading => status.isLoading && action != RecoveryAction.resendOtp;

  /// True once the last [action] has finished (success or failure).
  bool get finished => status.isSuccess || status.isFailure;

  RecoveryState copyWith({
    BlocStatus? status,
    RecoveryAction? action,
    String? otpReference,
    String? sentTo,
    String? resetToken,
    String? userIdSentTo,
    String? Function()? error,
  }) => RecoveryState(
    status: status ?? this.status,
    action: action ?? this.action,
    otpReference: otpReference ?? this.otpReference,
    sentTo: sentTo ?? this.sentTo,
    resetToken: resetToken ?? this.resetToken,
    userIdSentTo: userIdSentTo ?? this.userIdSentTo,
    error: error != null ? error() : this.error,
  );

  @override
  List<Object?> get props => [
    status,
    action,
    otpReference,
    sentTo,
    resetToken,
    userIdSentTo,
    error,
  ];
}
