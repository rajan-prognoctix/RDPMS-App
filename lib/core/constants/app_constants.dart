import 'package:flutter/foundation.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'RDPMS';
  static const String appFullName = 'Remote Diagnostic and Predictive Maintenance System';
  static const vendorName = 'Prognostix.ai';

  /// Shown on the splash screen. Keep in sync with `version` in pubspec.yaml.
  static const String appVersion = '1.0.0';

  /// How long the splash screen stays visible.
  static const Duration splashMinDuration = Duration(seconds: 2);

  /// Backend not deployed yet: no API is called; each response model's
  /// `mock()` data is shown instead (see `callApi`). Set to false together
  /// with the real `ApiEndpoints.baseUrl`.
  static const bool useMockApi = true;

  /// While [useMockApi] is true: how long each mock call waits, like a real
  /// server, so screens show their loader.
  static const Duration mockApiDelay = Duration(milliseconds: 800);

  /// Demo OTPs and other test data may be shown only with the mock API in a
  /// debug build — never in a release build (STQC "safe to host", §11.16).
  static const bool showDemoData = useMockApi && kDebugMode;

  /// Search lists (API B01–B09) change rarely; they are re-read after this
  /// time (API document §4: "the UI keeps them for 10 minutes").
  static const Duration lookupsMaxAge = Duration(minutes: 10);

  /// Alert Live asks F02 for new alerts this often while it is on screen,
  /// so an event reaches the app within 1 minute (§11.3, Annex D §18 — a
  /// default the Zonal Railway can change).
  static const Duration newAlertsPollInterval = Duration(minutes: 1);

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  /// SharedPreferences keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'cached_user';
  static const String lastSignInKey = 'last_sign_in';
  static const String profileNameKey = 'profile_name';
  static const String profilePhotoKey = 'profile_photo_path';
  static const String fcmTokenKey = 'fcm_token';
  static const String deviceIdKey = 'device_id';
  static const String deviceKeyKey = 'device_key';

  /// Set on first start; missing means a fresh install (see `LocalStorageImpl.create`).
  static const String installedKey = 'app_installed';
}
