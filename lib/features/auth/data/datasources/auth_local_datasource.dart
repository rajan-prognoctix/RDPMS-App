import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/user_data.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheUser(UserData user);
  UserData? getCachedUser();
  Future<void> clear();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences prefs;

  AuthLocalDataSourceImpl(this.prefs);

  @override
  Future<void> cacheUser(UserData user) =>
      prefs.setString(AppConstants.userKey, jsonEncode(user.toJson()));

  @override
  UserData? getCachedUser() {
    final raw = prefs.getString(AppConstants.userKey);
    if (raw == null) return null;
    try {
      return UserData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null;
    } on TypeError {
      // Saved by an older app version in another format.
      return null;
    }
  }

  @override
  Future<void> clear() async {
    await prefs.remove(AppConstants.userKey);
  }
}
