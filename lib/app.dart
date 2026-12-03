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
        BlocProvider(create: (_) => sl<ProfileBloc>()..add(const ProfileRequested())),
        BlocProvider(create: (_) => sl<NotificationsBloc>()..add(const NotificationsRequested())),
        BlocProvider(create: (_) => sl<LookupsBloc>()),
      ],
      // After every sign-in: load the search lists (B01–B09), this user's
      // notifications, and start asking F02 for new alerts.
      // After sign-out: stop asking and forget the notifications.
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (prev, curr) =>
            (curr is Authenticated) != (prev is Authenticated),
        listener: (context, state) {
          final notifications = context.read<NotificationsBloc>();
          if (state is Authenticated) {
            context.read<LookupsBloc>().add(const LookupsRequested());
            notifications
              ..add(const NotificationsRequested())
              ..add(const NotificationsPollingStarted());
          } else {
            notifications.add(const NotificationsPollingStopped());
            // Sign-in lists can depend on the user's jurisdiction: never
            // reuse them for the next user.
            context.read<LookupsBloc>().add(const LookupsCleared());
            // Signed out while inside the app (logout, session ended, or the
            // auto sign-in A05 failing after Splash already opened the
            // Dashboard with the saved user): always end on Login.
            if (state is Unauthenticated) appRouter.go(RouteNames.login);
          }
        },
        child: _SignOutOnSessionEnd(
          child: BlocSelector<AuthBloc, AuthState, Jurisdiction>(
            selector: (s) =>
                Jurisdiction.forUser(s.role, s.currentUser?.data?.jurisdiction),
            builder: (_, jurisdiction) => JurisdictionScope(
              jurisdiction: jurisdiction,
              child: MaterialApp.router(
                title: AppConstants.appName,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                routerConfig: appRouter,
              ),
            ),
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
