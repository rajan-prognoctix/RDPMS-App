import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_context.dart';
import '../bloc/notifications_bloc.dart';

/// App-bar bell: shows the unread count and opens Notifications (M22) full screen.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.watchRole();
    final jurisdiction = Jurisdiction.of(context);
    final unread = context.select((NotificationsBloc b) => b.state.unreadFor(role, jurisdiction));

    return IconButton(
      tooltip: unread == 0 ? 'Notifications' : 'Notifications, $unread unread',
      onPressed: () => context.push(RouteNames.notifications),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 99 ? '99+' : '$unread'),
        backgroundColor: AppColors.failure,
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}
