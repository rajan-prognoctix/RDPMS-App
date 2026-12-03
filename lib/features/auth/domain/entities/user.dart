import 'package:equatable/equatable.dart';

import '../../../../core/auth/user_role.dart';
import '../../data/models/user_data.dart';

class User extends Equatable {
  final UserData? data;

  const User({required this.data});

  /// User level from the login response; decides what the UI shows (§11.6).
  UserRole get role => UserRole.fromCode(data?.role);

  /// JE/SSE (Station level) who give the final feedback on PT / F alerts.
  bool get canReviewFeedback =>
      UserRole.isFeedbackReviewer(role, data?.designation);

  @override
  List<Object?> get props => [data];
}
