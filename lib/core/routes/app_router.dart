import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rdpms_app/features/home/presentation/pages/home_page.dart';
import 'package:rdpms_app/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/admin/domain/entities/admin_user.dart';
import '../../features/admin/presentation/bloc/admin_bloc.dart';
import '../../features/admin/presentation/pages/admin_page.dart';
import '../../features/admin/presentation/pages/create_user_page.dart';
import '../../injection_container.dart';
import '../../features/alerts/presentation/pages/alert_detail_page.dart';
import '../../features/alerts/presentation/pages/alerts_page.dart';
import '../../features/asset/presentation/pages/asset_detail_page.dart';
import '../../features/asset/presentation/pages/asset_utilization_page.dart';
import '../../features/auth/presentation/bloc/change_password_bloc.dart';
import '../../features/auth/presentation/pages/change_password_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/forgot_user_id_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/otp_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/legal/presentation/pages/legal_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/equipment_room/presentation/pages/equipment_room_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/performance/presentation/pages/actual_failure_page.dart';
import '../../features/performance/presentation/pages/performance_page.dart';
import '../../features/profile/presentation/pages/help_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/rdpms_health/presentation/pages/health_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/telemetry/presentation/pages/telemetry_page.dart';
import 'route_names.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// Root navigator, for UI started outside a page (push alert dialogs).
GlobalKey<NavigatorState> get rootNavigatorKey => _rootKey;

final appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: RouteNames.splash,
  routes: [
    // ---------- Auth ----------
    GoRoute(path: RouteNames.splash, builder: (_, _) => const SplashPage()),
    GoRoute(path: RouteNames.login, builder: (_, _) => const LoginPage()),
    GoRoute(path: RouteNames.otp, builder: (_, _) => const OtpPage()),
    GoRoute(path: RouteNames.register, builder: (_, _) => const RegisterPage()),
    // extra: reset token from the first sign-in (skip to the new password step).
    GoRoute(
      path: RouteNames.forgotPassword,
      builder: (_, state) => ForgotPasswordPage(resetToken: state.extra as String?),
    ),
    GoRoute(path: RouteNames.forgotUserId, builder: (_, _) => const ForgotUserIdPage()),
    GoRoute(
      path: RouteNames.privacyPolicy,
      builder: (_, _) => const LegalPage(document: LegalDocument.privacyPolicy),
    ),
    GoRoute(
      path: RouteNames.terms,
      builder: (_, _) => const LegalPage(document: LegalDocument.terms),
    ),

    // ---------- Bottom navigation (Annex G) ----------
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => HomeShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: RouteNames.dashboard, builder: (_, _) => const DashboardPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: RouteNames.alerts, builder: (_, _) => const AlertsPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: RouteNames.telemetry, builder: (_, _) => const TelemetryPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: RouteNames.health, builder: (_, _) => const HealthPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: RouteNames.equipmentRoom, builder: (_, _) => const EquipmentRoomPage()),
        ]),
      ],
    ),

    // ---------- Details (full screen, above the bottom bar) ----------
    GoRoute(
      path: '/alert-detail/:id',
      parentNavigatorKey: _rootKey,
      builder: (_, state) => AlertDetailPage(alertId: state.pathParameters['id']!),
    ),

    // ---------- "Others" menu (full screen, above the bottom bar) ----------
    GoRoute(path: RouteNames.assetDetail, parentNavigatorKey: _rootKey, builder: (_, _) => const AssetDetailPage()),
    GoRoute(path: RouteNames.assetUtilization, parentNavigatorKey: _rootKey, builder: (_, _) => const AssetUtilizationPage()),
    GoRoute(path: RouteNames.performance, parentNavigatorKey: _rootKey, builder: (_, _) => const PerformancePage()),
    GoRoute(path: RouteNames.actualFailures, parentNavigatorKey: _rootKey, builder: (_, _) => const ActualFailurePage()),
    GoRoute(path: RouteNames.admin, parentNavigatorKey: _rootKey, builder: (_, _) => const AdminPage()),
    GoRoute(
      path: RouteNames.adminCreateUser,
      parentNavigatorKey: _rootKey,
      // Shares the Admin page's bloc so the list refreshes after creating a user.
      builder: (_, state) {
        final bloc = state.extra;
        return bloc is AdminBloc
            ? BlocProvider.value(value: bloc, child: const CreateUserPage())
            : BlocProvider(create: (_) => sl<AdminBloc>()..add(const AdminRequested()), child: const CreateUserPage());
      },
    ),
    GoRoute(
      path: RouteNames.adminEditUser,
      parentNavigatorKey: _rootKey,
      // extra = (AdminBloc, AdminUser): edit that user with the Admin page's bloc.
      builder: (_, state) => switch (state.extra) {
        (final AdminBloc bloc, final AdminUser user) =>
          BlocProvider.value(value: bloc, child: CreateUserPage(initial: user)),
        _ => const AdminPage(),
      },
    ),
    GoRoute(path: RouteNames.profile, parentNavigatorKey: _rootKey, builder: (_, _) => const ProfilePage()),
    GoRoute(path: RouteNames.editProfile, parentNavigatorKey: _rootKey, builder: (_, _) => const EditProfilePage()),
    GoRoute(path: RouteNames.notifications, parentNavigatorKey: _rootKey, builder: (_, _) => const NotificationsPage()),
    GoRoute(path: RouteNames.help, parentNavigatorKey: _rootKey, builder: (_, _) => const HelpPage()),
    GoRoute(
      path: RouteNames.changePassword,
      parentNavigatorKey: _rootKey,
      builder: (_, _) => BlocProvider(
        create: (_) => sl<ChangePasswordBloc>(),
        child: const ChangePasswordPage(),
      ),
    ),
  ],
);
