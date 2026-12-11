import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/bloc_status.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/get_profile.dart';
import '../../domain/usecases/update_profile.dart';

part 'profile_event.dart';
part 'profile_state.dart';

/// App-wide profile state, so an edit shows at once on the User Profile page
/// and in the side-menu header.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfile getProfile;
  final UpdateProfile updateProfile;

  ProfileBloc({required this.getProfile, required this.updateProfile})
    : super(const ProfileState()) {
    on<ProfileRequested>(_onRequested);
    on<ProfileSaved>(_onSaved);
  }

  Future<void> _onRequested(
    ProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    // Step 1: show the loader (the page hides the old data meanwhile).
    emit(state.copyWith(status: BlocStatus.loading, error: () => null));
    final result = await getProfile(const NoParams());
    emit(
      result.match(
        (f) => state.copyWith(status: BlocStatus.failure, error: () => f.message),
        (p) => state.copyWith(status: BlocStatus.success, profile: p),
      ),
    );
  }

  /// Saves the name and photo; the result is in [ProfileState.saveStatus].
  Future<void> _onSaved(ProfileSaved event, Emitter<ProfileState> emit) async {
    emit(
      state.copyWith(saveStatus: BlocStatus.loading, saveError: () => null),
    );
    final result = await updateProfile(
      UpdateProfileParams(name: event.name.trim(), photoPath: event.photoPath),
    );
    emit(
      result.match(
        (f) => state.copyWith(
          saveStatus: BlocStatus.failure,
          saveError: () => f.message,
        ),
        (p) => state.copyWith(
          status: BlocStatus.success,
          profile: p,
          error: () => null,
          saveStatus: BlocStatus.success,
        ),
      ),
    );
  }
}
