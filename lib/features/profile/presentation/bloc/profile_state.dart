part of 'profile_bloc.dart';

final class ProfileState extends Equatable {
  /// Progress of the profile load.
  final BlocStatus status;
  final UserProfile? profile;
  final String? error;

  /// Progress of the last save (Edit profile).
  final BlocStatus saveStatus;
  final String? saveError;

  const ProfileState({
    this.status = BlocStatus.initial,
    this.profile,
    this.error,
    this.saveStatus = BlocStatus.initial,
    this.saveError,
  });

  /// True while Edit profile is saving.
  bool get saving => saveStatus.isLoading;

  ProfileState copyWith({
    BlocStatus? status,
    UserProfile? profile,
    String? Function()? error,
    BlocStatus? saveStatus,
    String? Function()? saveError,
  }) => ProfileState(
    status: status ?? this.status,
    profile: profile ?? this.profile,
    error: error != null ? error() : this.error,
    saveStatus: saveStatus ?? this.saveStatus,
    saveError: saveError != null ? saveError() : this.saveError,
  );

  @override
  List<Object?> get props => [status, profile, error, saveStatus, saveError];
}
