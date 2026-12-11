import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/auth/jurisdiction.dart';
import 'core/constants/app_constants.dart';
import 'core/network/api_client.dart';
import 'core/routes/app_router.dart';
import 'core/routes/route_names.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/connectivity/presentation/bloc/connectivity_bloc.dart';
import 'features/connectivity/presentation/widgets/offline_banner.dart';
import 'features/lookups/presentation/bloc/lookups_bloc.dart';
import 'features/notifications/presentation/bloc/notifications_bloc.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'injection_container.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<AuthBloc>()..add(const CurrentUserRequested()),
        ),
        BlocProvider(
          create: (_) => sl<ProfileBloc>()..add(const ProfileRequested()),
        ),
        // F03 is loaded only when the Notifications screen opens (and on its
        // pull to refresh) — not at sign-in, on the Dashboard or on reconnect.
        BlocProvider(create: (_) => sl<NotificationsBloc>()),
        BlocProvider(create: (_) => sl<LookupsBloc>()),
        BlocProvider(
          create: (_) =>
              sl<ConnectivityBloc>()..add(const ConnectivityStarted()),
        ),
      ],
      // After sign-out: forget the notifications and the search lists. Both
      // are loaded by the screen that needs them when it opens
      // (Notifications page for F03, LookupsGate for B01–B09).
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (prev, curr) =>
            (curr is Authenticated) != (prev is Authenticated),
        listener: (context, state) {
          if (state is! Authenticated) {
            context.read<NotificationsBloc>().add(const NotificationsCleared());
            // Sign-in lists can depend on the user's jurisdiction: never
            // reuse them for the next user.
            context.read<LookupsBloc>().add(const LookupsCleared());
            // Signed out while inside the app (logout, session ended, or the
            // auto sign-in A05 failing after Splash already opened the
            // Dashboard with the saved user): always end on Login.
            if (state is Unauthenticated) appRouter.go(RouteNames.login);
          }
        },
        child: _appBody(),
      ),
    );
  }

  Widget _appBody() {
    return _SignOutOnSessionEnd(
      child: BlocSelector<AuthBloc, AuthState, Jurisdiction>(
        selector: (s) => Jurisdiction.forUser(
          s.role,
          zones: s.currentUser?.data?.jurisdictionCodes?.zones ?? const [],
          divisions:
              s.currentUser?.data?.jurisdictionCodes?.divisions ?? const [],
          stations:
              s.currentUser?.data?.jurisdictionCodes?.stations ?? const [],
        ),
        builder: (_, jurisdiction) => JurisdictionScope(
          jurisdiction: jurisdiction,
          child: MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            routerConfig: appRouter,
            // "No internet connection" strip on every screen.
            builder: (_, child) =>
                OfflineBanner(child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }
}

/// Signs the user out and opens Login when the server says the session has
/// ended (401, e.g. signed in on another phone — §11.8, §11.16).
class _SignOutOnSessionEnd extends StatefulWidget {
  final Widget child;
  const _SignOutOnSessionEnd({required this.child});

  @override
  State<_SignOutOnSessionEnd> createState() => _SignOutOnSessionEndState();
}

class _SignOutOnSessionEndState extends State<_SignOutOnSessionEnd> {
  StreamSubscription<String>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = sl<ApiClient>().sessionEnded.listen((_) {
      if (!mounted || context.read<AuthBloc>().state is! Authenticated) return;
      context.read<AuthBloc>().add(const LogoutRequested());
      appRouter.go(RouteNames.login);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
