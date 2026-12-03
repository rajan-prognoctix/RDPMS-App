import 'dart:io';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Sign-in data kept on the phone:
/// - access token (secure storage): saved when a session starts (after OTP
///   or a known-phone sign-in, §11.7). While present, Splash signs in again
///   with the device key (A05). Logout removes it. [ApiClient] reads it here.
/// - device key (secure storage): returned by the server after the first OTP
///   on this phone; later sign-ins send it so no OTP is needed. Kept on logout.
/// - device id (SharedPreferences): made once per installation, sent with
///   every sign-in.
/// - last sign-in time, shown on the User Profile (SharedPreferences).
/// - Firebase push token (SharedPreferences).
///
/// Secrets live in the Android Keystore / iOS Keychain ("tokens in secure
/// storage", §2.5, §11.16). They are read once at start-up ([LocalStorageImpl.create])
/// and kept in memory, so the getters stay synchronous.
abstract class LocalStorage {
  Future<void> saveToken(String token);
  String? get token;
  bool get hasToken;

  /// Sign-out: forget the access token (the device key stays).
  Future<void> clearToken();

  Future<void> saveLastSignIn(DateTime time);
  DateTime? get lastSignIn;

  /// This installation's id (made on first use).
  String get deviceId;

  /// "ANDROID" or "IOS", as the API expects.
  String get platform;

  Future<void> saveDeviceKey(String deviceKey);
  String? get deviceKey;

  /// Firebase push token of this device, to send to the backend.
  Future<void> saveFcmToken(String token);
  String? get fcmToken;
}

class LocalStorageImpl implements LocalStorage {
  final SharedPreferences prefs;
  final FlutterSecureStorage secure;
  String? _token;
  String? _deviceKey;

  LocalStorageImpl._(this.prefs, this.secure, this._token, this._deviceKey);

  /// Reads the secrets from secure storage. Values saved by older versions in
  /// SharedPreferences are moved to secure storage once and then removed.
  static Future<LocalStorageImpl> create(
    SharedPreferences prefs, {
    FlutterSecureStorage secure = const FlutterSecureStorage(),
  }) async {
    Future<String?> load(String key) async {
      final legacy = prefs.getString(key);
      if (legacy != null) {
        await secure.write(key: key, value: legacy);
        await prefs.remove(key);
        return legacy;
      }
      return secure.read(key: key);
    }

    return LocalStorageImpl._(
      prefs,
      secure,
      await load(AppConstants.tokenKey),
      await load(AppConstants.deviceKeyKey),
    );
  }

  @override
  Future<void> saveToken(String token) {
    _token = token;
    return secure.write(key: AppConstants.tokenKey, value: token);
  }

  @override
  String? get token => _token;

  @override
  bool get hasToken => (token ?? '').isNotEmpty;

  @override
  Future<void> clearToken() {
    _token = null;
    return secure.delete(key: AppConstants.tokenKey);
  }

  @override
  Future<void> saveLastSignIn(DateTime time) =>
      prefs.setString(AppConstants.lastSignInKey, time.toIso8601String());

  @override
  DateTime? get lastSignIn {
    final value = prefs.getString(AppConstants.lastSignInKey);
    return value == null ? null : DateTime.tryParse(value);
  }

  @override
  String get deviceId {
    final saved = prefs.getString(AppConstants.deviceIdKey);
    if (saved != null) return saved;
    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(16).toRadixString(16),
    ).join().toUpperCase();
    prefs.setString(AppConstants.deviceIdKey, id);
    return id;
  }

  @override
  String get platform => Platform.isIOS ? 'IOS' : 'ANDROID';

  @override
  Future<void> saveDeviceKey(String deviceKey) {
    _deviceKey = deviceKey;
    return secure.write(key: AppConstants.deviceKeyKey, value: deviceKey);
  }

  @override
  String? get deviceKey => _deviceKey;

  @override
  Future<void> saveFcmToken(String token) =>
      prefs.setString(AppConstants.fcmTokenKey, token);

  @override
  String? get fcmToken => prefs.getString(AppConstants.fcmTokenKey);
}
