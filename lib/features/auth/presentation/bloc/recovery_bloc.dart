import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../data/models/otp_models.dart';
import '../../domain/usecases/otp_usecases.dart';

part 'recovery_event.dart';
part 'recovery_state.dart';

/// Forgot password, forgot user ID and first sign-in (API A02, A03, A11, A12).
/// Each action ends in [BlocStatus.success] or [BlocStatus.failure] (with the
/// message in [RecoveryState.error]); the page moves to the next step or
/// shows the error from a BlocListener.
class RecoveryBloc extends Bloc<RecoveryEvent, RecoveryState> {
  final RequestOtp requestOtp;
  final VerifyOtp verifyOtp;
  final ResendOtp resendOtp;
  final SetPassword setPassword;

  RecoveryBloc({
    required this.requestOtp,
    required this.verifyOtp,
    required this.resendOtp,
    required this.setPassword,
  }) : super(const RecoveryState()) {
    on<RecoveryResetTokenProvided>(_onResetTokenProvided);
    on<RecoveryOtpRequested>(_onOtpRequested);
    on<RecoveryOtpResendRequested>(_onOtpResendRequested);
    on<RecoveryOtpSubmitted>(_onOtpSubmitted);
    on<RecoveryPasswordSubmitted>(_onPasswordSubmitted);
  }

  static const _startAgain = 'Please start again.';

  /// First sign-in: the sign-in reply already gave the reset token.
  void _onResetTokenProvided(
    RecoveryResetTokenProvided event,
    Emitter<RecoveryState> emit,
  ) => emit(state.copyWith(resetToken: event.resetToken));

  /// A02 — send an OTP to the registered mobile.
  Future<void> _onOtpRequested(
    RecoveryOtpRequested event,
    Emitter<RecoveryState> emit,
  ) async {
    emit(_started(RecoveryAction.sendOtp));
    final result = await requestOtp(event.request);
    emit(
      result.match(
        (failure) => _failed(failure.message),
        (otp) => state.copyWith(
          status: BlocStatus.success,
          otpReference: otp.otpReference,
          sentTo: otp.sentTo,
        ),
      ),
    );
  }

  /// A12 — send the same OTP again.
  Future<void> _onOtpResendRequested(
    RecoveryOtpResendRequested event,
    Emitter<RecoveryState> emit,
  ) async {
    emit(_started(RecoveryAction.resendOtp));
    final reference = state.otpReference;
    if (reference == null) return emit(_failed(_startAgain));
    final result = await resendOtp(
      ResendOtpParams(otpReference: reference, sentTo: state.sentTo),
    );
    emit(
      result.match(
        (failure) => _failed(failure.message),
        (otp) => state.copyWith(
          status: BlocStatus.success,
          otpReference: otp.otpReference,
          sentTo: otp.sentTo,
        ),
      ),
    );
  }

  /// A03 — check the OTP; keeps the reset token or where the user ID was sent.
  Future<void> _onOtpSubmitted(
    RecoveryOtpSubmitted event,
    Emitter<RecoveryState> emit,
  ) async {
    emit(_started(RecoveryAction.verifyOtp));
    final reference = state.otpReference;
    if (reference == null) return emit(_failed(_startAgain));
    final result = await verifyOtp(
      OtpVerifyRequestModel(otpReference: reference, otp: event.otp),
    );
    emit(
      result.match(
        (failure) => _failed(failure.message),
        (reply) => state.copyWith(
          status: BlocStatus.success,
          resetToken: reply.resetToken,
          userIdSentTo: reply.userIdSentTo,
        ),
      ),
    );
  }

  /// A11 — save the new password.
  Future<void> _onPasswordSubmitted(
    RecoveryPasswordSubmitted event,
    Emitter<RecoveryState> emit,
  ) async {
    emit(_started(RecoveryAction.setPassword));
    final resetToken = state.resetToken;
    if (resetToken == null) return emit(_failed(_startAgain));
    final result = await setPassword(
      SetPasswordRequestModel(
        resetToken: resetToken,
        newPassword: event.newPassword,
      ),
    );
    emit(
      result.match(
        (failure) => _failed(failure.message),
        (_) => state.copyWith(status: BlocStatus.success),
      ),
    );
  }

  RecoveryState _started(RecoveryAction action) => state.copyWith(
    action: action,
    status: BlocStatus.loading,
    error: () => null,
  );

  RecoveryState _failed(String message) =>
      state.copyWith(status: BlocStatus.failure, error: () => message);
}
