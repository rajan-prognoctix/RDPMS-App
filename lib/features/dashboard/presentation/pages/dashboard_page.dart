import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/mock/mock_models.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/filter_bar.dart';
import '../../../../core/widgets/rdpms_app_bar.dart';
import '../../../../injection_container.dart';
import '../../../connectivity/presentation/widgets/reload_when_online.dart';
import '../../../lookups/domain/entities/lookup_lists.dart';
import '../../../lookups/presentation/widgets/lookups_gate.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/entities/server_utilisation.dart';
import '../bloc/dashboard_bloc.dart';
import '../widgets/asset_group_card.dart';
import '../../../../core/widgets/stale_data_note.dart';

/// Dashboard (Annex E §6, Annex G): live asset status, sensor/IoT health, server utilisation.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DashboardBloc>(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  /// True during pull to refresh: the RefreshIndicator shows its own
  /// spinner, so the data stays on screen instead of the full loader.
  bool _refreshing = false;

  /// Pull to refresh: reload the dashboard (C01, C02) for the last searched
  /// filter. The search lists are not reloaded here (LookupsGate keeps them).
  Future<void> _refresh() async {
    final dashboard = context.read<DashboardBloc>();
    setState(() => _refreshing = true);
    dashboard.add(const DashboardRefreshed());
    try {
      await dashboard.stream.firstWhere((s) => !s.status.isLoading);
    } on StateError {
      // The bloc closed first (e.g. signed out): nothing to wait for.
    }
    if (mounted) setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DashboardBloc>().state;
    final summary = state.summary;
    final loading = state.loading && !_refreshing;

    return Scaffold(
      appBar: const RdpmsAppBar(title: 'Dashboard'),
      // Only Zone ▸ Division ▸ Station lists (B01–B03) are needed here.
      body: LookupsGate(
        kinds: LookupKind.places,
        child: ReloadWhenOnline(
          // Back online: reload C01, C02 for the last searched filter.
          onReconnect: (context) =>
              context.read<DashboardBloc>().add(const DashboardRefreshed()),
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              // Pull to refresh works even when the content is short.
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                // Reports the jurisdiction filter on first build, which loads C01.
                FilterBar(
                  onSearch: (f) => context.read<DashboardBloc>().add(
                    DashboardRequested(SearchFilterRequest.fromLocation(f)),
                  ),
                ),
                Padding(
                  padding: AppSpacing.screenPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (loading) const AppLoader(),
                      if (summary == null && !loading)
                        EmptyState(
                          state.error ?? 'No data',
                          icon: Icons.error_outline,
                        ),
                      if (!loading &&
                          state.error != null &&
                          state.loadedAt != null)
                        StaleDataNote(loadedAt: state.loadedAt!),
                      if (!loading && summary != null) ...[
                        _TotalCard(
                          total: summary.total.total,
                          healthy: summary.total.healthy,
                          predictive: summary.total.predictive,
                          failure: summary.total.failure,
                        ),
                        const SectionTitle('Signalling assets'),
                        // Two cards per row; the card sets its own height (two-line name).
                        for (var i = 0; i < summary.assetTypes.length; i += 2)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _assetCard(summary.assetTypes[i]),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: i + 1 < summary.assetTypes.length
                                      ? _assetCard(summary.assetTypes[i + 1])
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        const SectionTitle('RDPMS health'),
                        Row(
                          children: [
                            Expanded(
                              child: _HealthCard(
                                title: 'Sensors',
                                healthy: summary.sensors.healthy,
                                failed: summary.sensors.failed,
                                // Switch to the Health tab (bottom bar index 3).
                                onTap: () => context.go(RouteNames.health),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _HealthCard(
                                title: 'IoT',
                                healthy: summary.iots.healthy,
                                failed: summary.iots.failed,
                                onTap: () => context.go(RouteNames.health),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (!loading && state.utilisation != null) ...[
                        const SectionTitle('RDPMS application server'),
                        _ServerUsageCard(usage: state.utilisation!),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _assetCard(AssetTypeCount t) => AssetGroupCard(
    group: DashboardGroup(t.name, t.healthy, t.predictive, t.failure),
  );
}

class _TotalCard extends StatelessWidget {
  final int total, healthy, predictive, failure;
  const _TotalCard({
    required this.total,
    required this.healthy,
    required this.predictive,
    required this.failure,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total assets: $total',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Row(
                children: [
                  Expanded(
                    flex: healthy,
                    child: Container(height: 10, color: AppColors.healthy),
                  ),
                  Expanded(
                    flex: predictive,
                    child: Container(height: 10, color: AppColors.predictive),
                  ),
                  Expanded(
                    flex: failure,
                    child: Container(height: 10, color: AppColors.failure),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CounterChip(
                  label: 'Healthy',
                  count: healthy,
                  color: AppColors.healthy,
                ),
                const SizedBox(width: 8),
                CounterChip(
                  label: 'Predictive',
                  count: predictive,
                  color: AppColors.predictive,
                ),
                const SizedBox(width: 8),
                CounterChip(
                  label: 'Failure',
                  count: failure,
                  color: AppColors.failure,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthCard extends StatelessWidget {
  final String title;
  final int healthy, failed;
  final VoidCallback onTap;
  const _HealthCard({
    required this.title,
    required this.healthy,
    required this.failed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                'Healthy - $healthy',
                style: const TextStyle(color: AppColors.healthy),
              ),
              Text(
                'Failed - $failed',
                style: const TextStyle(color: AppColors.failure),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// % utilisation of CPU, RAM & storage; must stay ≤ 70 % (§11.4).
class _ServerUsageCard extends StatelessWidget {
  final ServerUtilisation usage;
  const _ServerUsageCard({required this.usage});

  @override
  Widget build(BuildContext context) {
    Widget bar(String label, double v) {
      final color = v > usage.limit / 100
          ? AppColors.failure
          : AppColors.healthy;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(width: 64, child: Text(label)),
            Expanded(
              child: LinearProgressIndicator(
                value: v,
                minHeight: 8,
                color: color,
                backgroundColor: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            SizedBox(
              width: 48,
              child: Text('${(v * 100).round()}%', textAlign: TextAlign.end),
            ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          children: [
            bar('CPU', usage.cpu / 100),
            bar('RAM', usage.ram / 100),
            bar('Storage', usage.storage / 100),
            const SizedBox(height: 4),
            Text(
              'Limit: ${usage.limit.round()}% of available hardware',
              style: TextStyle(fontSize: 11, color: Colors.black45),
            ),
          ],
        ),
      ),
    );
  }
}
