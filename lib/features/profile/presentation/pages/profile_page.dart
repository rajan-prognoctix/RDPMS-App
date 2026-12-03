import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/logout_dialog.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/registered_device.dart';
import '../bloc/profile_bloc.dart';

/// User Profile (Annex E §14) + training/manuals accessible in-app (§18.3).
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final lastSignIn = sl<LocalStorage>().lastSignIn;

    return SafeArea(
      top: false,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Unauthenticated) context.go(RouteNames.login);
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('User Profile'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit profile',
                onPressed: () => context.push(RouteNames.editProfile),
              ),
            ],
          ),
          bottomNavigationBar: Padding(
            padding: AppSpacing.cardPadding,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.failure,
                side: const BorderSide(color: AppColors.failure, width: 1.5),
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () async {
                if (!await confirmLogout(context) || !context.mounted) return;
                context.read<AuthBloc>().add(const LogoutRequested());
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ),
          body: ListView(
            padding: AppSpacing.screenPadding,
            children: [
              BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  final p = state.profile;
                  if (p == null) {
                    return const AppLoader();
                  }
                  return Card(
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        children: [
                          UserAvatar(name: p.name, photoPath: p.photoPath),
                          const SizedBox(height: 8),
                          Text(
                            p.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text('${p.designation} · ${p.roleLabel} level user'),
                          const Divider(height: 24),
                          InfoRow('Mobile', p.mobile),
                          InfoRow('Email', p.email),
                          InfoRow('Jurisdiction', p.jurisdiction),
                          InfoRow(
                            'Last sign-in',
                            lastSignIn == null
                                ? '–'
                                : DateFormats.dateTime12h(lastSignIn),
                          ),
                          InfoRow('Vendor', p.vendor),
                        ],
                      ),
                    ),
                  );
                },
              ),
              BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  final devices = state.profile?.devices;
                  if (devices == null) return const SizedBox.shrink();
                  return _MyDevices(devices: devices);
                },
              ),
              const SectionTitle('Help & training'),
              Card(
                child: Column(
                  children: [
                    for (final (icon, title) in const [
                      (Icons.menu_book_outlined, 'Training manual'),
                      (
                        Icons.ondemand_video_outlined,
                        'Training video tutorial',
                      ),
                      (
                        Icons.build_outlined,
                        'Installation & commissioning manual',
                      ),
                      (Icons.troubleshoot, 'Troubleshooting manual'),
                    ])
                      ListTile(
                        leading: Icon(icon),
                        title: Text(title),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => showComingSoon(context, title),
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

/// "My devices" (design W23): devices bound to the account (§11.7–11.8).
class _MyDevices extends StatelessWidget {
  final List<RegisteredDevice> devices;

  const _MyDevices({required this.devices});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('My devices'),
        AppCard(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < devices.length; i++) ...[
                if (i > 0) const Divider(height: 20),
                _DeviceTile(device: devices[i]),
              ],
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.neutralSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'To change a device, ask your Admin to reset it.',
                        style: AppTextStyles.caption,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One device in three short lines: type + badge, OS / client chips,
/// then the Registered date.
class _DeviceTile extends StatelessWidget {
  final RegisteredDevice device;

  const _DeviceTile({required this.device});

  IconData get _platformIcon => switch (device.platform.toLowerCase()) {
    'android' => Icons.android,
    'ios' => Icons.phone_iphone,
    _ => Icons.computer_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final d = device;
    final isMobile = d.kind == DeviceKind.mobile;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            isMobile
                ? Icons.smartphone_outlined
                : Icons.desktop_windows_outlined,
            color: AppColors.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(d.kind.label, style: AppTextStyles.cardTitle),
                  ),
                  StatusBadge(
                    text: d.isThisDevice ? 'This device' : 'Registered',
                    color: AppColors.healthy,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  _InfoChip(icon: _platformIcon, text: d.platform),
                  _InfoChip(
                    icon: isMobile ? Icons.apps : Icons.language,
                    text: d.client,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _DeviceValue('Registered', DateFormats.dateDash(d.registeredOn)),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.neutralSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textLabel),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textLabel,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceValue extends StatelessWidget {
  final String label;
  final String value;

  const _DeviceValue(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(width: 6),
        Text(
          value,
          style: AppTextStyles.mono.copyWith(
            fontSize: 13,
            color: AppColors.textMain,
          ),
        ),
      ],
    );
  }
}
