import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/lookups/lookups.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../auth/presentation/bloc/auth_context.dart';
import '../../../connectivity/presentation/bloc/connectivity_context.dart';
import '../../domain/entities/app_notification.dart';
import '../bloc/notifications_bloc.dart';

/// Notifications (M22): alerts sent to mobile (Annex D §1) in the Annex D §3
/// message format, newest first. The newest unread failure alert is shown on
/// top with Ack / Alert Live. Tapping a notification opens its details
/// (D §1: "On clicking of the particular alert, the detailed technical
/// information should come"). Only kinds for the user's role and stations in
/// their jurisdiction are listed.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  /// True during pull to refresh: the RefreshIndicator shows its own
  /// spinner, so the list stays on screen instead of the full loader.
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    // Step 1: the screen opens → load the notification list (F03).
    context.read<NotificationsBloc>().add(const NotificationsRequested());
  }

  /// Pull to refresh: load F03 again; the spinner ends once it has replied.
  Future<void> _refresh() async {
    final bloc = context.read<NotificationsBloc>();
    setState(() => _refreshing = true);
    bloc.add(const NotificationsRequested());
    await bloc.stream.firstWhere((s) => !s.status.isLoading);
    if (mounted) setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final role = context.watchRole();
    final online = context.watchIsOnline();
    final jurisdiction = Jurisdiction.of(context);
    // Step 2: while F03 is loading, show the loader.
    final loading =
        context.select((NotificationsBloc b) => b.state.loading) &&
        !_refreshing;
    // Step 3: then show the list (or the error / "No notifications").
    final error = context.select((NotificationsBloc b) => b.state.error);
    final items = context.select(
      (NotificationsBloc b) => b.state.visibleTo(role, jurisdiction),
    );
    final hasUnread = items.any((n) => !n.read);

    final highlight = items
        .where(
          (n) =>
              !n.read &&
              n.kind == NotificationKind.sigFailure &&
              !n.isRepeat &&
              n.escalatedTo == null,
        )
        .firstOrNull;
    final rest = [
      for (final n in items)
        if (n != highlight) n,
    ];
    final today = DateUtils.dateOnly(DateTime.now());
    final todayItems = rest.where((n) => !n.time.isBefore(today)).toList();
    final earlierItems = rest.where((n) => n.time.isBefore(today)).toList();

    final page = SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Notifications'),
          actions: [
            if (hasUnread)
              IconButton(
                tooltip: 'Mark all as read',
                icon: const Icon(Icons.done_all),
                onPressed: () => context.read<NotificationsBloc>().add(
                  const AllNotificationsMarkedRead(),
                ),
              ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: loading
              ? ListView(
                  padding: AppSpacing.screenPadding,
                  children: const [AppLoader()],
                )
              : items.isEmpty
              ? ListView(
                  padding: AppSpacing.screenPadding,
                  children: [
                    error != null
                        ? EmptyState(error, icon: Icons.error_outline)
                        : const _EmptyState(),
                  ],
                )
              : ListView(
                  padding: AppSpacing.screenPadding,
                  children: [
                    if (highlight != null) ...[
                      _NewFailureCard(
                        notification: highlight,
                        // Offline: no Ack (needs the server); "Open" still works.
                        canAck: role.canControl && online,
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (todayItems.isNotEmpty) ...[
                      _SectionTitle(
                        highlight == null ? 'Today' : 'Earlier today',
                      ),
                      _NotificationList(items: todayItems),
                      const SizedBox(height: 16),
                    ],
                    if (earlierItems.isNotEmpty) ...[
                      const _SectionTitle('Earlier'),
                      _NotificationList(items: earlierItems),
                      const SizedBox(height: 16),
                    ],
                    const Text(
                      'Repeat alerts follow the interval set in Admin → Configuration until '
                      'feedback and remarks are given.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );

    // A refresh failed while a list is on screen: the bloc keeps the old list,
    // so tell the user it could not be refreshed. (With no list, the error
    // is shown in place of the list.)
    return BlocListener<NotificationsBloc, NotificationsState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status &&
          curr.status.isFailure &&
          curr.notifications.isNotEmpty,
      listener: (context, state) =>
          _showError(context, state.error ?? 'Could not refresh notifications'),
      child: page,
    );
  }
}

void _showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Opens what a notification is about and marks it read.
void _open(BuildContext context, AppNotification n) {
  context.read<NotificationsBloc>().add(NotificationMarkedRead(n.id));
  final kind = n.kind;
  if (kind.isSignalling && n.alertId != null) {
    context.push(RouteNames.alertDetail(n.alertId!));
  } else if (kind.isHealth) {
    context.go(RouteNames.health);
  } else if (kind == NotificationKind.maintenanceModeActive) {
    context.go(RouteNames.alerts);
  } else if (kind == NotificationKind.security) {
    context.push(RouteNames.admin);
  }
}

Color _kindColor(NotificationKind kind) => switch (kind) {
  NotificationKind.sigFailure => AppColors.failure,
  NotificationKind.sigPredictive => AppColors.predictive,
  NotificationKind.maintenanceModeActive => AppColors.maintenance,
  NotificationKind.security => AppColors.navy,
  _ => AppColors.failure, // RDPMS health: device / network failed
};

String _timeLabel(DateTime t) {
  final now = DateTime.now();
  if (now.difference(t).inMinutes < 1) return 'now';
  return DateUtils.isSameDay(t, now)
      ? DateFormats.time(t)
      : DateFormats.date(t);
}

/// Newest unread failure alert, highlighted (M22 top card).
class _NewFailureCard extends StatelessWidget {
  final AppNotification notification;
  final bool canAck;

  const _NewFailureCard({required this.notification, required this.canAck});

  @override
  Widget build(BuildContext context) {
    final n = notification;
    // Asset type of the notified asset, from the B05 asset list.
    final typeCode = Lookups.assets
        .where((a) => a.sc == n.sc && a.assetNumberCode == n.assetNumberCode)
        .firstOrNull
        ?.assetTypeCode;
    final assetType = typeCode == null ? null : Lookups.assetTypeName(typeCode);
    final acking = context.select(
      (NotificationsBloc b) =>
          b.state.ackStatus.isLoading && b.state.ackAlertId == n.alertId,
    );

    final card = Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.failure.withValues(alpha: 0.45)),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.14),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 4, color: AppColors.failure),
            Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'New failure alert',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.failure,
                          ),
                        ),
                      ),
                      Text(
                        _timeLabel(n.time),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${n.sc} · ${n.assetNumberCode}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        if (assetType != null) TextSpan(text: '  $assetType'),
                      ],
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textMain,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${n.causeCode} · ${DateFormats.time(n.time)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GradientButton(
                          label: canAck ? 'Ack and open' : 'Open',
                          loading: acking,
                          onPressed: () {
                            // Ack is a Station-level control function (§11.6):
                            // send it first; the listener below opens the alert
                            // once the server has saved it.
                            if (canAck && n.alertId != null) {
                              context.read<NotificationsBloc>().add(
                                NotificationAlertAcknowledged(n.alertId!),
                              );
                            } else {
                              _open(context, n);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                          ),
                          onPressed: () {
                            context.read<NotificationsBloc>().add(
                              NotificationMarkedRead(n.id),
                            );
                            context.go(RouteNames.alerts);
                          },
                          child: const Text('Alert Live'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    // Ack finished: open the alert on success, show the error otherwise.
    return BlocListener<NotificationsBloc, NotificationsState>(
      listenWhen: (prev, curr) =>
          prev.ackStatus != curr.ackStatus && curr.ackAlertId == n.alertId,
      listener: (context, state) {
        if (state.ackStatus.isSuccess) _open(context, n);
        if (state.ackStatus.isFailure) {
          _showError(
            context,
            state.ackError ?? 'Could not acknowledge the alert',
          );
        }
      },
      child: card,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textLabel,
      ),
    ),
  );
}

/// White card of notification rows separated by dividers (M22 list).
class _NotificationList extends StatelessWidget {
  final List<AppNotification> items;
  const _NotificationList({required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            _NotificationRow(notification: items[i]),
          ],
        ],
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  final AppNotification notification;
  const _NotificationRow({required this.notification});

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final tags = [
      if (n.isRepeat) 'Repeat ${n.repeatCount}',
      if (n.escalatedTo != null) 'Escalated to ${n.escalatedTo}',
    ];

    return Semantics(
      button: true,
      label: n.read ? null : 'Unread',
      child: InkWell(
        onTap: () => _open(context, n),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _kindColor(n.kind),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.kind.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: n.read ? FontWeight.w500 : FontWeight.w700,
                        color: AppColors.textMain,
                      ),
                    ),
                    if (tags.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [for (final t in tags) _Tag(t)],
                      ),
                    ],
                    const SizedBox(height: 2),
                    Text(
                      n.message,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMain,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (n.detail != null &&
                        n.kind != NotificationKind.sensorFailure &&
                        n.kind != NotificationKind.networkFailure) ...[
                      const SizedBox(height: 2),
                      Text(
                        n.detail!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _timeLabel(n.time),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  if (!n.read) ...[
                    const SizedBox(height: 6),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  const _Tag(this.text);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.neutralSoft,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textLabel,
      ),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 80),
    child: Column(
      children: [
        Icon(
          Icons.notifications_none_outlined,
          size: 48,
          color: AppColors.textMuted,
        ),
        SizedBox(height: 12),
        Text(
          'No notifications',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 4),
        Text(
          'New alerts for your stations will appear here.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
      ],
    ),
  );
}
