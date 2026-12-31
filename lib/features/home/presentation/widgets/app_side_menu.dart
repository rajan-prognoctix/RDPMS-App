import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/routes/sub_tabs.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/logout_dialog.dart';
import '../../../../core/widgets/track_art_painter.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../../core/auth/user_role.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_context.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';

/// Left side menu for the bottom-navigation tabs: user profile header (same
/// navy gradient as the Login header), every page of the app in the Annex E
/// sidebar order (Dashboard · Alerts ▸ · Telemetry ▸ · RDPMS Health ▸ ·
/// Equipment room ▸ · Asset ▸ · Performance · Admin · User Profile), then
/// Notifications, Help & training (§18.3), the legal pages and Logout.
///
/// Items follow the user's role (Annex E §1: "UI template may be filtered to
/// show only relevant icons"): the same rules as the pages' own tabs. Sub-pages
/// open as a drop-down group (Annex E: "sub-tabs … as a drop-down menu
/// vertically"); a group left with one page shows as a single item.
class AppSideMenu extends StatelessWidget {
  /// Profile photo URL, when the API provides one. Null shows initials.
  final String? photoUrl;

  const AppSideMenu({super.key, this.photoUrl});

  static List<Object> _itemsFor(UserRole role) {
    final reports = role.canViewReports;
    return [
      const _Section('Monitoring'),
      const _Link(
        Icons.dashboard_outlined,
        'Dashboard',
        RouteNames.dashboard,
        tab: true,
      ),
      _Group(Icons.warning_amber_outlined, 'Alerts', [
        const _Link(
          Icons.notifications_active_outlined,
          'Alert Live',
          RouteNames.alerts,
          tab: true,
          subTab: SubTabs.live,
        ),
        if (reports) ...const [
          _Link(
            Icons.history,
            'Alert History',
            RouteNames.alerts,
            tab: true,
            subTab: SubTabs.history,
          ),
          _Link(
            Icons.summarize_outlined,
            'Alert Summary',
            RouteNames.alerts,
            tab: true,
            subTab: SubTabs.summary,
          ),
        ],
        if (role.canViewMaintenance)
          const _Link(
            Icons.engineering_outlined,
            'Maintenance mode',
            RouteNames.alerts,
            tab: true,
            subTab: SubTabs.maintenance,
          ),
        if (reports) ...const [
          _Link(
            Icons.rate_review_outlined,
            'PT / F review',
            RouteNames.alerts,
            tab: true,
            subTab: SubTabs.review,
          ),
          _Link(
            Icons.repeat,
            'Repeat alerts',
            RouteNames.alerts,
            tab: true,
            subTab: SubTabs.repeats,
          ),
        ],
      ]),
      _Group(Icons.show_chart, 'Telemetry', [
        const _Link(
          Icons.sensors,
          'Telemetry Live',
          RouteNames.telemetry,
          tab: true,
          subTab: SubTabs.live,
        ),
        if (reports)
          const _Link(
            Icons.history,
            'Telemetry History',
            RouteNames.telemetry,
            tab: true,
            subTab: SubTabs.history,
          ),
      ]),
      _Group(Icons.monitor_heart_outlined, 'RDPMS Health', [
        const _Link(
          Icons.sensors,
          'Health Live',
          RouteNames.health,
          tab: true,
          subTab: SubTabs.live,
        ),
        if (reports)
          const _Link(
            Icons.summarize_outlined,
            'Health Summary',
            RouteNames.health,
            tab: true,
            subTab: SubTabs.summary,
          ),
      ]),
      _Group(Icons.thermostat_outlined, 'Equipment Room', [
        const _Link(
          Icons.sensors,
          'Equipment Room Live',
          RouteNames.equipmentRoom,
          tab: true,
          subTab: SubTabs.live,
        ),
        if (reports)
          const _Link(
            Icons.history,
            'Equipment Room History',
            RouteNames.equipmentRoom,
            tab: true,
            subTab: SubTabs.history,
          ),
      ]),
      if (reports) ...[
        const _Section('Reports'),
        const _Group(Icons.inventory_2_outlined, 'Asset', [
          _Link(Icons.list_alt, 'Asset Detail', RouteNames.assetDetail),
          _Link(
            Icons.bar_chart,
            'Asset Utilization',
            RouteNames.assetUtilization,
          ),
        ]),
        _Group(Icons.speed, 'Performance', [
          const _Link(Icons.speed, 'Performance', RouteNames.performance),
          if (role.canEnterActualFailures)
            const _Link(
              Icons.add_task,
              'Actual failure entry',
              RouteNames.actualFailures,
            ),
        ]),
      ],
      const _Section('More'),
      const _Link(
        Icons.notifications_outlined,
        'Notifications',
        RouteNames.notifications,
      ),
      if (role.canOpenAdmin)
        const _Link(
          Icons.admin_panel_settings_outlined,
          'Admin',
          RouteNames.admin,
        ),
      const _Link(Icons.person_outline, 'User Profile', RouteNames.profile),
      const _Link(Icons.menu_book_outlined, 'Help & training', RouteNames.help),
      const _Link(
        Icons.privacy_tip_outlined,
        'Privacy Policy',
        RouteNames.privacyPolicy,
      ),
      const _Link(
        Icons.description_outlined,
        'Terms & Conditions',
        RouteNames.terms,
      ),
    ];
  }

  /// How long the drawer takes to close (Flutter's drawer settle time is 246 ms).
  static const _drawerCloseDuration = Duration(milliseconds: 220);

  /// Closes the menu first, waits for it to finish sliding out, then opens
  /// [link]: a bottom-bar tab (and its sub-tab) is switched to with `go`,
  /// any other page opens full screen on top of the current tab.
  Future<void> _open(
    BuildContext context,
    _Link link, {
    bool single = false,
  }) async {
    final router = GoRouter.of(context);
    Scaffold.of(context).closeDrawer();
    await Future<void>.delayed(_drawerCloseDuration);
    if (!link.tab) {
      router.push(link.route);
      return;
    }
    // A page with one tab has no sub-tabs to switch to.
    if (link.subTab != null && !single) {
      subTabRequests.request(link.route, link.subTab!);
    }
    router.go(link.route);
  }

  Future<void> _confirmLogout(BuildContext context) async {
    if (!await confirmLogout(context) || !context.mounted) return;
    final bloc = context.read<AuthBloc>();
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    bloc.add(const LogoutRequested());
    router.go(RouteNames.login);
  }

  Widget _tile(BuildContext context, Object item) => switch (item) {
    _Section(:final label) => _SectionLabel(label),
    _Link() => _MenuTile(
      icon: item.icon,
      label: item.label,
      onTap: () => _open(context, item),
    ),
    // A group with one page left: show it as one item named after the group.
    _Group(:final icon, :final label, :final links) when links.length == 1 =>
      _MenuTile(
        icon: icon,
        label: label,
        onTap: () => _open(context, links.single, single: true),
      ),
    _Group(:final icon, :final label, :final links) => ExpansionTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: _MenuTile.labelStyle),
      tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      childrenPadding: const EdgeInsets.only(left: 16),
      shape: const Border(),
      collapsedShape: const Border(),
      iconColor: AppColors.textMuted,
      collapsedIconColor: AppColors.textMuted,
      children: [
        for (final link in links)
          _MenuTile(
            icon: link.icon,
            label: link.label,
            dense: true,
            onTap: () => _open(context, link),
          ),
      ],
    ),
    _ => const SizedBox.shrink(),
  };

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final items = _itemsFor(context.watchRole());

    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(16)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProfileHeader(
            photoUrl: photoUrl,
            onTap: () => _open(
              context,
              const _Link(
                Icons.person_outline,
                'User Profile',
                RouteNames.profile,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [for (final item in items) _tile(context, item)],
            ),
          ),
          const Divider(height: 1),
          _MenuTile(
            icon: Icons.logout,
            label: 'Logout',
            color: AppColors.failure,
            onTap: () => _confirmLogout(context),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screen,
              0,
              AppSpacing.screen,
              bottomInset + 12,
            ),
            child: const Text(
              'Version ${AppConstants.appVersion}',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

/// One page in the menu. [tab]: a bottom-bar tab page, opened with `go`
/// (and [subTab] selected); otherwise pushed full screen.
class _Link {
  final IconData icon;
  final String label;
  final String route;
  final bool tab;
  final String? subTab;

  const _Link(
    this.icon,
    this.label,
    this.route, {
    this.tab = false,
    this.subTab,
  });
}

/// A drop-down group of sub-pages (Annex E sidebar "▸").
class _Group {
  final IconData icon;
  final String label;
  final List<_Link> links;

  const _Group(this.icon, this.label, this.links);
}

/// A small heading between parts of the menu.
class _Section {
  final String label;
  const _Section(this.label);
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        14,
        AppSpacing.screen,
        4,
      ),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

/// Navy gradient header with avatar, name, designation/level and jurisdiction.
class _ProfileHeader extends StatelessWidget {
  final String? photoUrl;
  final VoidCallback onTap;

  const _ProfileHeader({required this.photoUrl, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    // Name and photo as edited on the User Profile page.
    final profile = context.select((ProfileBloc b) => b.state.profile);
    final name = profile?.name ?? '';

    return Semantics(
      button: true,
      label: 'Open user profile',
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
          child: Stack(
            children: [
              const Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: TrackArtPainter(trackBottomInset: 14),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  topInset + 24,
                  AppSpacing.screen,
                  32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryLight.withValues(
                              alpha: 0.45,
                            ),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: UserAvatar(
                        name: name,
                        photoPath: profile?.photoPath,
                        photoUrl: photoUrl,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${profile?.designation ?? ''} · '
                      '${context.watchRole().label} level user',
                      style: const TextStyle(
                        color: AppColors.onNavyMuted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profile?.jurisdiction ?? '',
                      style: const TextStyle(
                        color: AppColors.onNavyMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final bool dense;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.dense = false,
  });

  static const labelStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textMain,
  );

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      dense: dense,
      leading: Icon(
        icon,
        color: color ?? AppColors.primary,
        size: dense ? 20 : null,
      ),
      title: Text(
        label,
        style: color == null ? labelStyle : labelStyle.copyWith(color: color),
      ),
      trailing: color == null
          ? const Icon(Icons.chevron_right, color: AppColors.textMuted)
          : null,
      onTap: onTap,
    );
  }
}
