/// REST paths of the RDPMS backend.
///
/// Source: "RDPMS UI APIs — requirements for the backend" (docs/, 25-11-2026).
/// The backend's base path is `/api`; every path below is relative to it, so
/// [baseUrl] must end with `/api` once the real server is connected.
/// IDs (A01, B01 …) are the API IDs used in that document.
class ApiEndpoints {
  ApiEndpoints._();

  /// RDPMS API Gateway (Swagger: http://20.219.19.202:5001/swagger).
  static const String baseUrl = 'http://20.219.19.202:5001/api';

  /// Endpoints already matched to the Swagger and called on the real server,
  /// even while `AppConstants.useMockApi` is true. Add each API here once it
  /// is updated; the rest still return their mock data.
  static const Set<String> live = {
    // A — sign-in and session
    login, // A01
    otpRequest, // A02
    otpVerify, // A03
    deviceAutoLogin, // A05
    me, // A09
    changePassword, // A10
    setPassword, // A11
    otpResend, // A12
    // B — search lists
    zones, // B01
    divisions, // B02
    stations, // B03
    assetTypes, // B04
    assets, // B05
    alertTypes, // B06
    causes, // B07
    roomTypes, // B08
    assetMakes, // B09
    // C — dashboard
    dashboardSummary, // C01
    systemUtilisation, // C02
    // D — alerts (D02 and D03 are matched in [_livePatterns])
    alertsLive, // D01
    alertsHistory, // D05
    alertsSummary, // D06
    alertsRepeats, // D11
    // F — alert delivery
    devicePushToken, // F01
    newAlerts, // F02
    // G, H — telemetry and health
    telemetryLive, // G01
    telemetryHistory, // G02
    parameters, // G03
    healthLive, // H01
    healthPictorial, // H02
    healthSummary, // H03
    // I, J, K — equipment room, asset, performance
    equipmentRoomLive, // I01
    equipmentRoomHistory, // I02
    assetDetail, // J01
    assetUtilization, // J02
    performance, // K01
    actualFailures, // K02 (K03 POST uses the same path)
    // L — admin
    adminAudit, // L05
  };

  /// Live endpoints with an id in the path: D02 alert details and D03 Ack.
  /// The server's alert ids are numbers (Swagger: int64).
  static final List<RegExp> _livePatterns = [
    RegExp(r'^/alerts/\d+$'), // D02
    RegExp(r'^/alerts/\d+/ack$'), // D03
  ];

  /// True when [path] is in [live] or matches a live pattern.
  static bool isLive(String path) =>
      live.contains(path) || _livePatterns.any((p) => p.hasMatch(path));

  // ---------------------------------------------------------------------------
  // A — Sign-in, accounts and session
  // ---------------------------------------------------------------------------

  /// A01 / A04 — sign in with user ID + password (sends the OTP on a new
  /// computer / phone). A04 adds client, deviceId, platform, deviceKey.
  static const String login = '/auth/login';

  /// A02 — request OTP for forgot password / forgot user ID.
  static const String otpRequest = '/auth/otp/request';

  /// A03 / A04 — verify OTP (sign-in, first sign-in, forgot password, forgot user ID).
  static const String otpVerify = '/auth/otp/verify';

  /// A12 — resend OTP.
  static const String otpResend = '/auth/otp/resend';

  /// A05 — auto sign-in on a known phone.
  static const String deviceAutoLogin = '/auth/device/auto-login';

  /// A06 — sign out.
  static const String logout = '/auth/logout';

  /// A11 — set password (first sign-in and forgot password).
  static const String setPassword = '/auth/password/set';

  /// A09 — my profile, role and menus (GET).
  static const String me = '/me';

  /// A10 — change own password.
  static const String changePassword = '/me/password';

  // ---------------------------------------------------------------------------
  // B — Search lists (lookups)
  // ---------------------------------------------------------------------------

  /// B01 — zones.
  static const String zones = '/lookups/zones';

  /// B02 — divisions.
  static const String divisions = '/lookups/divisions';

  /// B03 — stations.
  static const String stations = '/lookups/stations';

  /// B04 — asset types.
  static const String assetTypes = '/lookups/asset-types';

  /// B05 — asset numbers.
  static const String assets = '/lookups/assets';

  /// B06 — alert types.
  static const String alertTypes = '/lookups/alert-types';

  /// B07 — cause codes (query `assetType`, optional).
  static const String causes = '/lookups/causes';

  /// B08 — equipment room types.
  static const String roomTypes = '/lookups/room-types';

  /// B09 — asset makes.
  static const String assetMakes = '/lookups/asset-makes';

  /// G03 — parameters and limits per asset type (query `assetType`).
  static const String parameters = '/lookups/parameters';

  // ---------------------------------------------------------------------------
  // C — Dashboard
  // ---------------------------------------------------------------------------

  /// C01 — dashboard summary.
  static const String dashboardSummary = '/dashboard/summary';

  /// C02 — server utilisation (web only).
  static const String systemUtilisation = '/system/utilisation';

  // ---------------------------------------------------------------------------
  // D — Alerts, feedback and PT / F review
  // ---------------------------------------------------------------------------

  /// D01 — Alert Live with counts.
  static const String alertsLive = '/alerts/live';

  /// D02 — alert details (GET).
  static String alertDetail(String id) => '/alerts/$id';

  /// D03 — acknowledge alert (mobile only).
  static String alertAck(String id) => '/alerts/$id/ack';

  /// D04 — give feedback T / PT / F / M.
  static String alertFeedback(String id) => '/alerts/$id/feedback';

  /// D05 — Alert History.
  static const String alertsHistory = '/alerts/history';

  /// D06 — Alert Summary.
  static const String alertsSummary = '/alerts/summary';

  /// D07 — PT / F alerts in review (query `stage`: AWAITING_VENDOR,
  /// AWAITING_REVIEW, CLOSED).
  static const String alertReviews = '/alerts/reviews';

  /// D08 — vendor remark on PT / F.
  static String alertVendorRemark(String id) => '/alerts/$id/vendor-remark';

  /// D09 — JE/SSE final feedback.
  static String alertReview(String id) => '/alerts/$id/review';

  /// D10 — JE/SSE change of feedback or remarks of a cleared alert. Not live.
  static String alertFeedbackChange(String id) => '/alerts/$id/feedback/change';

  /// D11 — repeat alerts (promptness of staff).
  static const String alertsRepeats = '/alerts/repeats';

  // ---------------------------------------------------------------------------
  // E — Maintenance mode
  // ---------------------------------------------------------------------------

  /// E01 — active maintenance mode list.
  static const String maintenanceActive = '/maintenance/active';

  /// E02 — activate / change maintenance mode.
  static const String maintenance = '/maintenance';

  /// E03 — clear maintenance mode.
  static String maintenanceClear(String id) => '/maintenance/$id/clear';

  // ---------------------------------------------------------------------------
  // F — Alert delivery and live updates
  // ---------------------------------------------------------------------------

  /// F01 — register phone for push alerts (mobile only).
  static const String devicePushToken = '/devices/push-token';

  /// F02 — new alerts raised after a time (GET, query `since`).
  static const String newAlerts = '/alerts/new';

  /// F03 — notification list (mobile only, query `since`).
  static const String notifications = '/notifications';

  /// F04 — live updates SignalR hub (bearer token as `access_token`).
  static const String liveHub = '/hubs/live';

  // FCM token APIs (addendum at the end of the document).

  /// Register FCM token (skip if the token is sent with the login API).
  static const String registerFcmToken = '/register/fcm_token';

  /// Update FCM token (PUT).
  static const String updateFcmToken = '/update/fcm_token';

  /// Deactivate FCM token on logout (PUT).
  static const String deactivateFcmToken = '/deactivate/fcm_token';

  // ---------------------------------------------------------------------------
  // G, H — Telemetry and RDPMS health
  // ---------------------------------------------------------------------------

  /// G01 — Telemetry Live.
  static const String telemetryLive = '/telemetry/live';

  /// G02 — Telemetry History.
  static const String telemetryHistory = '/telemetry/history';

  /// H01 — RDPMS Health Live.
  static const String healthLive = '/health/live';

  /// H02 — health pictorial.
  static const String healthPictorial = '/health/pictorial';

  /// H03 — RDPMS Health Summary.
  static const String healthSummary = '/health/summary';

  // ---------------------------------------------------------------------------
  // I, J, K — Equipment room, asset and performance
  // ---------------------------------------------------------------------------

  /// I01 — equipment room live.
  static const String equipmentRoomLive = '/equipment-room/live';

  /// I02 — equipment room history.
  static const String equipmentRoomHistory = '/equipment-room/history';

  /// J01 — Asset Detail.
  static const String assetDetail = '/assets/detail';

  /// J02 — Asset Utilization.
  static const String assetUtilization = '/assets/utilization';

  /// K01 — Performance.
  static const String performance = '/performance';

  /// K02 (GET, query `station`, `date`) / K03 (POST) — actual failures.
  static const String actualFailures = '/performance/actual-failures';

  // ---------------------------------------------------------------------------
  // L — Admin (HQ and Division only)
  // ---------------------------------------------------------------------------

  /// L01 — users list (GET) and add (POST).
  static const String adminUsers = '/admin/users';

  /// L01 — edit, unlock, disable a user (PUT).
  static String adminUser(String userId) => '/admin/users/$userId';

  /// L03 — reset a user's device.
  static String adminUserDeviceReset(String userId) =>
      '/admin/users/$userId/device/reset';

  /// L03 — approve a user's pending device.
  static String adminUserDeviceApprove(String userId) =>
      '/admin/users/$userId/device/approve';

  /// L04 — configurable parameters (GET read, PUT save).
  static const String adminConfig = '/admin/config';

  /// L05 — audit log.
  static const String adminAudit = '/admin/audit';
}
