import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../features/auth/domain/usecases/session_usecases.dart';
import '../../firebase_options.dart';
import '../../injection_container.dart';
import '../routes/app_router.dart';
import '../routes/route_names.dart';
import '../storage/token_storage.dart';
import 'push_alert_dialog.dart';

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class PushNotificationService {
  PushNotificationService._();

  static final _messaging = FirebaseMessaging.instance;
  static String? _pendingAlertId;

  /// Call once from main(), after Firebase.initializeApp().
  static Future<void> init() async {
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);

    // Ask to show notifications (Android 13+ and iOS).
    await _messaging.requestPermission();

    // iOS: no system banner while the app is open — the dialog is shown instead.
    await _messaging.setForegroundNotificationPresentationOptions(alert: false, badge: true, sound: true);

    /// 1. App open.
    FirebaseMessaging.onMessage.listen(_showDialog);

    /// 2. App in background, notification tapped.
    FirebaseMessaging.onMessageOpenedApp.listen(_openAlert);

    /// 3. App was closed, opened by tapping the notification.
    final initial = await _messaging.getInitialMessage();
    if (initial != null) _openAlert(initial);

    appRouter.routerDelegate.addListener(_openPendingAlert);

    await getFcmToken();
    // ignore: deprecated_member_use
    _messaging.onTokenRefresh.listen((token) => _saveToken(token, refreshed: true));
  }

  /// The FCM token saved in SharedPreferences (send this to the backend).
  static String? get savedFcmToken => sl<LocalStorage>().fcmToken;

  /// True when the user is signed in and past Splash / Login / OTP.
  static bool get _isSignedIn {
    final path = appRouter.routerDelegate.currentConfiguration.uri.path;
    const signedOutPages = [
      RouteNames.splash,
      RouteNames.login,
      RouteNames.otp,
    ];
    return sl<LocalStorage>().hasToken && !signedOutPages.contains(path);
  }

  static void _showDialog(RemoteMessage message) {
    final context = rootNavigatorKey.currentContext;
    if (context == null || !_isSignedIn) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          PushAlertDialog(message: message, onView: () => _openAlert(message)),
    );
  }

  static void _openAlert(RemoteMessage message) {
    final alertId = message.data['alert_id'] as String?;
    if (alertId == null) return;
    _pendingAlertId = alertId;
    _openPendingAlert();
  }

  static void _openPendingAlert() {
    final alertId = _pendingAlertId;
    if (alertId == null || !_isSignedIn) return;
    _pendingAlertId = null;
    // After the current frame, so it doesn't run while the router is busy.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => appRouter.push(RouteNames.alertDetail(alertId)),
    );
  }

  /// Gets the current FCM token, saves it in SharedPreferences and prints it.
  /// Returns null if Firebase can't give one yet.
  static Future<String?> getFcmToken() async {
    try {
      // iOS needs the APNs token before an FCM token can be made.
      if (defaultTargetPlatform == TargetPlatform.iOS && await _messaging.getAPNSToken() == null) {
        if (kDebugMode) {
          debugPrint('FCM token:-------> no APNs token yet (use a real iPhone and upload the APNs key).');
        }
        return null;
      }
      // ignore: deprecated_member_use
      final token = await _messaging.getToken();
      if (token != null) await _saveToken(token);
      return token;
    } catch (e) {
      if (kDebugMode) debugPrint('FCM token error:--------> $e');
      return null;
    }
  }

  /// Deletes the current FCM token and creates a new one (saved + printed).
  /// Use it when the backend says the token is invalid, or to test.
  static Future<String?> refreshFcmToken() async {
    try {
      // ignore: deprecated_member_use
      await _messaging.deleteToken();
    } catch (e) {
      if (kDebugMode) debugPrint('FCM token delete error:--------> $e');
    }
    return getFcmToken();
  }

  static Future<void> _saveToken(String token, {bool refreshed = false}) async {
    await sl<LocalStorage>().saveFcmToken(token);
    if (kDebugMode) {
      debugPrint(refreshed ? 'FCM TOKEN (refreshed):--------> $token' : 'FCM TOKEN:--------> $token');
    }
    // A new token while signed in: tell the backend (FCM addendum, PUT
    // /update/fcm_token). At sign-in the token is sent with F01.
    if (refreshed && sl<LocalStorage>().hasToken) {
      await sl<UpdatePushToken>()(token);
    }
  }
}
