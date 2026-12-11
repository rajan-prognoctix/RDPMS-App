import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/api_client.dart';
import 'core/services/network_info.dart';
import 'core/services/photo_picker_service.dart';
import 'core/storage/token_storage.dart';
import 'features/admin/admin_injection.dart';
import 'features/alerts/alerts_injection.dart';
import 'features/asset/asset_injection.dart';
import 'features/auth/data/datasources/auth_local_datasource.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/change_password.dart';
import 'features/auth/domain/usecases/get_current_user.dart';
import 'features/auth/domain/usecases/login.dart';
import 'features/auth/domain/usecases/logout.dart';
import 'features/auth/domain/usecases/otp_usecases.dart';
import 'features/auth/domain/usecases/session_usecases.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/change_password_bloc.dart';
import 'features/auth/presentation/bloc/recovery_bloc.dart';
import 'features/connectivity/presentation/bloc/connectivity_bloc.dart';
import 'features/dashboard/dashboard_injection.dart';
import 'features/equipment_room/equipment_room_injection.dart';
import 'features/lookups/lookups_injection.dart';
import 'features/performance/performance_injection.dart';
import 'features/rdpms_health/health_injection.dart';
import 'features/telemetry/telemetry_injection.dart';
import 'features/notifications/data/datasources/notification_remote_datasource.dart';
import 'features/notifications/data/repositories/notification_repository_impl.dart';
import 'features/notifications/domain/repositories/notification_repository.dart';
import 'features/notifications/domain/usecases/notification_usecases.dart';
import 'features/notifications/presentation/bloc/notifications_bloc.dart';
import 'features/profile/data/datasources/profile_local_datasource.dart';
import 'features/profile/data/repositories/profile_repository_impl.dart';
import 'features/profile/domain/repositories/profile_repository.dart';
import 'features/profile/domain/usecases/get_profile.dart';
import 'features/profile/domain/usecases/update_profile.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ---------- External ----------
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  // ---------- Core ----------
  // Secrets (token, device key) are read from secure storage once here.
  final storage = await LocalStorageImpl.create(prefs);
  sl.registerLazySingleton<LocalStorage>(() => storage);
  sl.registerLazySingleton<ApiClient>(() => ApiClient(sl()));
  sl.registerLazySingleton<PhotoPickerService>(() => PhotoPickerServiceImpl());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

  // ---------- Feature: Internet status ----------
  sl.registerFactory(() => ConnectivityBloc(networkInfo: sl()));

  // ---------- Feature: Auth ----------
  _initAuth();

  // ---------- Feature: Profile ----------
  _initProfile();

  // ---------- Feature: Admin ----------
  initAdmin();

  // ---------- Feature: Notifications ----------
  _initNotifications();

  // ---------- Feature: Search lists (lookups) ----------
  initLookups();

  // ---------- Feature: Alerts, feedback, maintenance mode ----------
  initAlerts();

  // ---------- Feature: Dashboard ----------
  initDashboard();

  // ---------- Feature: Telemetry, RDPMS health, Equipment room ----------
  initTelemetry();
  initHealth();
  initEquipmentRoom();

  // ---------- Feature: Asset, Performance ----------
  initAsset();
  initPerformance();
}

void _initNotifications() {
  // Singleton so the read state stays for the session (F03 has no "mark read" API).
  sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(remote: sl()),
  );
  sl.registerLazySingleton(() => GetNotifications(sl()));
  sl.registerLazySingleton(() => MarkNotificationRead(sl()));
  sl.registerLazySingleton(() => MarkAllNotificationsRead(sl()));
  sl.registerFactory(
    () => NotificationsBloc(
      getNotifications: sl(),
      markNotificationRead: sl(),
      markAllNotificationsRead: sl(),
      acknowledgeAlert: sl(),
    ),
  );
}

void _initProfile() {
  sl.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(local: sl()),
  );
  sl.registerLazySingleton(() => GetProfile(sl()));
  sl.registerLazySingleton(() => UpdateProfile(sl()));
  sl.registerFactory(() => ProfileBloc(getProfile: sl(), updateProfile: sl()));
}

void _initAuth() {
  //Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl()),
  );

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remote: sl(), local: sl(), storage: sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => Login(sl()));
  sl.registerLazySingleton(() => RequestOtp(sl()));
  sl.registerLazySingleton(() => VerifyOtp(sl()));
  sl.registerLazySingleton(() => ResendOtp(sl()));
  sl.registerLazySingleton(() => SetPassword(sl()));
  sl.registerLazySingleton(() => AutoLogin(sl()));
  sl.registerLazySingleton(() => RefreshCurrentUser(sl()));
  sl.registerLazySingleton(() => UpdatePushToken(sl()));
  sl.registerLazySingleton(() => RegisterPushToken(sl()));
  sl.registerLazySingleton(() => Logout(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton(() => ChangePassword(sl()));

  // Blocs (factory: new instance each time it's requested)
  sl.registerFactory(
    () => AuthBloc(
      login: sl(),
      verifyOtp: sl(),
      resendOtp: sl(),
      autoLogin: sl(),
      logout: sl(),
      getCurrentUser: sl(),
      refreshCurrentUser: sl(),
    ),
  );
  sl.registerFactory(
    () => RecoveryBloc(
      requestOtp: sl(),
      verifyOtp: sl(),
      resendOtp: sl(),
      setPassword: sl(),
    ),
  );
  sl.registerFactory(() => ChangePasswordBloc(changePassword: sl()));
}
