import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../domain/usecases/change_password.dart';

part 'change_password_event.dart';
part 'change_password_state.dart';

/// Change password page (A10, User Profile action, Annex E §14).
class ChangePasswordBloc
    extends Bloc<ChangePasswordEvent, ChangePasswordState> {
  final ChangePassword changePassword;

  ChangePasswordBloc({required this.changePassword})
    : super(const ChangePasswordState()) {
    on<ChangePasswordSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    ChangePasswordSubmitted event,
    Emitter<ChangePasswordState> emit,
  ) async {
    emit(const ChangePasswordState(status: BlocStatus.loading));
    final result = await changePassword(
      ChangePasswordParams(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      ),
    );
    emit(
      result.match(
        (f) => ChangePasswordState(status: BlocStatus.failure, error: f.message),
        (_) => const ChangePasswordState(status: BlocStatus.success),
      ),
    );
  }
}
