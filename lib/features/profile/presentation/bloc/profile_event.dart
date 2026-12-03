part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

/// App start and after every sign-in: load the user's profile.
final class ProfileRequested extends ProfileEvent {
  const ProfileRequested();
}

/// "Save" on Edit profile: name and photo (null removes the photo).
final class ProfileSaved extends ProfileEvent {
  final String name;
  final String? photoPath;

  const ProfileSaved({required this.name, required this.photoPath});

  @override
  List<Object?> get props => [name, photoPath];
}
