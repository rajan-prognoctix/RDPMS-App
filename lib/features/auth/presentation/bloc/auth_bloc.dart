import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/user_role.dart';
import '../../../../core/usecase/usecase.dart';
import '../../data/models/login_response_model.dart';
import '../../data/models/otp_models.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/login.dart';
import '../../domain/usecases/logout.dart';
import '../../domain/usecases/otp_usecases.dart';
import '../../domain/usecases/session_usecases.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Sign-in flow (§11.7, API A01–A06, A09, A12):
/// Login → (new phone) OTP → Dashboard, or Login → Dashboard on a known phone.
/// BLoC depends only on use cases (domain), never on repositories/API.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final Login login;
  final VerifyOtp verifyOtp;
  final ResendOtp resendOtp;
  final AutoLogin autoLogin;
  final Logout logout;
  final GetCurrentUser getCurrentUser;
  final RefreshCurrentUser refreshCurrentUser;

  AuthBloc({
    required this.login,
    required this.verifyOtp,
    required this.resendOtp,
    required this.autoLogin,
    required this.logout,
    required this.getCurrentUser,
    required this.refreshCurrentUser,
  }) : super(const AuthInitial()) {
    on<LoginRequested>(_onLogin);
    on<OtpSubmitted>(_onOtpSubmitted);
    on<OtpResendRequested>(_onOtpResend);
    on<AutoLoginRequested>(_onAutoLogin);
    on<CurrentUserRequested>(_onCurrentUser);
    on<LogoutRequested>(_onLogout);
  }

  Future<void> _onLogin(LoginRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await login(
      LoginParams(userId: event.userId, password: event.password),
    );
    emit(result.fold((failure) => AuthError(failure.message), _stateFor));
    await _completeUser(emit);
  }

  /// The login reply may carry only id, name and role. When the jurisdiction
  /// or designation is missing, read them once from A09 (GET /me), so the
  /// filters show only the user's own places and JE/SSE get the PT / F
  /// review tab from the first screen. Keeps the signed-in user on error.
  Future<void> _completeUser(Emitter<AuthState> emit) async {
    final current = state;
    if (current is! Authenticated) return;
    final data = current.user.data;
    if (data?.jurisdictionCodes != null && data?.designation != null) return;
    final fresh = (await refreshCurrentUser(const NoParams())).toNullable();
    if (fresh != null && state is Authenticated) emit(Authenticated(fresh));
  }

  Future<void> _onOtpSubmitted(
    OtpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! OtpRequired) return;
    emit(
      OtpRequired(
        otpReference: current.otpReference,
        sentTo: current.sentTo,
        verifying: true,
      ),
    );

    final result = await verifyOtp(
      OtpVerifyRequestModel(otpReference: current.otpReference, otp: event.otp),
    );
    emit(
      result.fold(
        (failure) => OtpRequired(
          otpReference: current.otpReference,
          sentTo: current.sentTo,
          error: failure.message,
        ),
        _stateFor,
      ),
    );
    await _completeUser(emit);
  }

  Future<void> _onOtpResend(
    OtpResendRequested event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! OtpRequired) return;
    final result = await resendOtp(
      ResendOtpParams(
        otpReference: current.otpReference,
        sentTo: current.sentTo,
      ),
    );
    emit(
      result.fold(
        (failure) => OtpRequired(
          otpReference: current.otpReference,
          sentTo: current.sentTo,
          error: failure.message,
        ),
        (otp) =>
            OtpRequired(otpReference: otp.otpReference, sentTo: otp.sentTo),
      ),
    );
  }

  Future<void> _onAutoLogin(
    AutoLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await autoLogin(const NoParams());
    emit(
      result.fold(
        (_) => const Unauthenticated(),
        (user) => Authenticated(user),
      ),
    );
  }

  Future<void> _onCurrentUser(
    CurrentUserRequested event,
    Emitter<AuthState> emit,
  ) async {
    final cached = (await getCurrentUser(const NoParams())).toNullable();
    if (cached == null) return;
    emit(Authenticated(cached));

    // Reload role and jurisdiction from the server; keep the saved user on error.
    final fresh = (await refreshCurrentUser(const NoParams())).toNullable();
    if (fresh != null && state is Authenticated) emit(Authenticated(fresh));
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    // Signed out at once; the server calls finish in the background. Emitting
    // after them could overwrite a sign-in made meanwhile.
    emit(const Unauthenticated());
    await logout(const NoParams());
  }

  /// Next step after a sign-in or OTP reply.
  AuthState _stateFor(LoginResponseModel response) {
    final session = response.session;
    if (session != null) return Authenticated(User(data: session.user));
    if (response.otpRequired) {
      return OtpRequired(
        otpReference: response.otpReference ?? '',
        sentTo: response.sentTo ?? '',
      );
    }
    if (response.mustChangePassword) {
      return PasswordChangeRequired(response.resetToken ?? '');
    }
    return const AuthError('Unexpected response from server');
  }
}
