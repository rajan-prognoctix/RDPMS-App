import 'dart:io';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Sign-in data kept on the phone:
/// - access token (SharedPreferences, as decided by the team on 2026-12-07;
///   the spec §2.5 / §11.16 asks for secure storage, revisit before STQC):
///   saved when a session starts. While present, Splash opens the Dashboard
///   directly. Logout removes it. [ApiClient] sends it as the Bearer token on
///   every call.
/// - device key (secure storage): returned by the server after the first OTP
///   on this phone; later sign-ins send it so no OTP is needed. Kept on logout.
/// - device id (SharedPreferences): made once per installation, sent with
///   every sign-in.
/// - last sign-in time, shown on the User Profile (SharedPreferences).
/// - Firebase push token (SharedPreferences).
///
/// The device key lives in the Android Keystore / iOS Keychain. It is read
/// once at start-up ([LocalStorageImpl.create]) and kept in memory, so the
/// getters stay synchronous.
abstract class LocalStorage {
  Future<void> saveToken(String token);
  String? get token;
  bool get hasToken;

  /// Sign-out: forget the access token (the device key stays).
  Future<void> clearToken();

  /// Logout: removes all SharedPreferences data (token, saved user, last
  /// sign-in, profile name and photo, …) except what belongs to this phone
  /// rather than the user: device id, install flag and Firebase push token.
  /// The device key in secure storage also stays.
  Future<void> clearSession();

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
  String? _deviceKey;

  LocalStorageImpl._(this.prefs, this.secure, this._deviceKey);

  /// Reads the device key from secure storage and moves values saved by older
  /// versions to their current place (see the class comment).
  static Future<LocalStorageImpl> create(
    SharedPreferences prefs, {
    FlutterSecureStorage secure = const FlutterSecureStorage(),
  }) async {
    // Fresh install: iOS keeps Keychain items after the app is deleted, so a
    // reinstall would find the old token and device key and skip sign-in and
    // OTP. SharedPreferences is wiped on uninstall, so no install flag there
    // means a new installation: start with empty secure storage. Older
    // versions had no flag but did save a device id, so those are kept.
    final isNewInstall =
        !prefs.containsKey(AppConstants.installedKey) &&
        !prefs.containsKey(AppConstants.deviceIdKey);
    if (isNewInstall) await secure.deleteAll();
    await prefs.setBool(AppConstants.installedKey, true);

    // Access token: a token saved in secure storage by an older version is
    // moved to SharedPreferences once, so the user stays signed in.
    final secureToken = await secure.read(key: AppConstants.tokenKey);
    if (secureToken != null) {
      if (!prefs.containsKey(AppConstants.tokenKey)) {
        await prefs.setString(AppConstants.tokenKey, secureToken);
      }
      await secure.delete(key: AppConstants.tokenKey);
    }

    // Device key: one saved in SharedPreferences by an older version is moved
    // to secure storage once.
    Future<String?> loadSecure(String key) async {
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
      await loadSecure(AppConstants.deviceKeyKey),
    );
  }

  @override
  Future<void> saveToken(String token) =>
      prefs.setString(AppConstants.tokenKey, token);

  @override
  String? get token => prefs.getString(AppConstants.tokenKey);

  @override
  bool get hasToken => (token ?? '').isNotEmpty;

  @override
  Future<void> clearToken() => prefs.remove(AppConstants.tokenKey);

  /// Phone-level keys kept by [clearSession].
  static const _deviceKeys = {
    AppConstants.deviceIdKey,
    AppConstants.installedKey,
    AppConstants.fcmTokenKey,
  };

  @override
  Future<void> clearSession() async {
    for (final key in prefs.getKeys().difference(_deviceKeys)) {
      await prefs.remove(key);
    }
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
