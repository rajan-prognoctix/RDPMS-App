import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/filter_bar.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/health_live.dart';
import '../../domain/entities/station_health.dart';
import '../bloc/health_live_bloc.dart';
import '../../../connectivity/presentation/widgets/reload_when_online.dart';
import '../../../../core/widgets/stale_data_note.dart';

/// RDPMS Health Live (Annex E §9.1, Annex G): totals, faulty items (H01),
/// table or pictorial view (H02).
class HealthLiveTab extends StatelessWidget {
  const HealthLiveTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HealthLiveBloc>(),
      child: const _HealthLiveView(),
    );
  }
}

class _HealthLiveView extends StatefulWidget {
  const _HealthLiveView();

  @override
  State<_HealthLiveView> createState() => _HealthLiveViewState();
}

class _HealthLiveViewState extends State<_HealthLiveView> {
  String _view = 'Table';
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // FilterBar reports a restricted jurisdiction itself; otherwise load all here.
    if (!_started) {
      _started = true;
      if (!Jurisdiction.of(context).isRestricted) {
        _search(const LocationFilter());
      }
    }
  }

  /// Last searched place, reloaded when the phone is back online.
  LocationFilter? _location;

  /// Place of the last H02 call, so the Pictorial view calls it only once
  /// per search.
  SearchFilterRequest? _pictorialRequest;

  /// H01 totals and faults; H02 stations only when the Pictorial view is
  /// shown (the Table view doesn't use them).
  void _search(LocationFilter location) {
    _location = location;
    final request = SearchFilterRequest.fromLocation(location);
    context.read<HealthLiveBloc>().add(HealthLiveRequested(request));
    _pictorialRequest = null;
    if (_view == 'Pictorial') _loadPictorial();
  }

  void _loadPictorial() {
    final request = SearchFilterRequest.fromLocation(
      _location ?? const LocationFilter(),
    );
    if (request.sameAs(_pictorialRequest)) return;
    _pictorialRequest = request;
    context.read<HealthLiveBloc>().add(HealthPictorialRequested(request));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HealthLiveBloc>().state;
    final live = state.live;

    return ReloadWhenOnline(
      // Back online: reload with the current filter.
      onReconnect: (_) => _search(_location ?? const LocationFilter()),
      child: ListView(
        children: [
          FilterBar(
            extraFilters: [
              ViewToggle(
                options: const ['Table', 'Pictorial'],
                selected: _view,
                onChanged: (v) {
                  setState(() => _view = v);
                  if (v == 'Pictorial') _loadPictorial();
                },
              ),
            ],
            onSearch: _search,
          ),
          Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.loading) const AppLoader(),
                if (live == null && !state.loading)
                  EmptyState(
                    state.anyError ?? 'No data',
                    icon: Icons.error_outline,
                  ),
                if (!state.loading &&
                    state.error != null &&
                    state.loadedAt != null)
                  StaleDataNote(loadedAt: state.loadedAt!),
                if (!state.loading && live != null) ...[
                  _Totals(live.totals),
                  const SectionTitle('Faulty items'),
                  if (_view == 'Table')
                    AppDataTable(
                      columns: const [
                        'Station',
                        'Asset Type',
                        'Asset No.',
                        'Faulty Sensor',
                        'Faulty IoT',
                        'Faulty Network',
                        'Faulty Stn Gateway',
                      ],
                      rows: live.faults
                          .map(
                            (f) => <Object>[
                              f.station,
                              f.assetTypeName ?? '—',
                              f.assetNumber ?? '—',
                              f.faultySensor ?? '—',
                              f.faultyIot ?? '—',
                              f.faultyNetwork ?? '—',
                              f.faultyGateway ?? '—',
                            ],
                          )
                          .toList(),
                    )
                  else
                    _PictorialView(state.stations ?? const []),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  final HealthTotals totals;
  const _Totals(this.totals);

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.2,
      children: [
        _TotalTile(
          'Sensors',
          totals.sensors,
          totals.faultySensors,
          Icons.sensors,
        ),
        _TotalTile('IoTs', totals.iots, totals.faultyIots, Icons.memory),
        _TotalTile('Network', totals.network, totals.faultyNetwork, Icons.lan),
        _TotalTile(
          'Stn gateway',
          totals.gateways,
          totals.faultyGateways,
          Icons.router,
        ),
      ],
    );
  }
}

class _TotalTile extends StatelessWidget {
  final String title;
  final int total, faulty;
  final IconData icon;
  const _TotalTile(this.title, this.total, this.faulty, this.icon);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.card),
        child: Row(
          children: [
            Icon(icon, color: AppColors.neutral),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text('Total $total', style: const TextStyle(fontSize: 12)),
                  Text(
                    'Faulty $faulty',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.failure,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Station view: gateway and network → IoTs, each with sensor dots.
/// Green = working, red = failed (Annex E §9.1); health codes as in Annex A p.60–62.
class _PictorialView extends StatelessWidget {
  final List<StationHealth> stations;
  const _PictorialView(this.stations);

  @override
  Widget build(BuildContext context) {
    if (stations.isEmpty) return const EmptyState('No stations');
    return Column(
      children: stations.map((s) {
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatusLine(
                  icon: Icons.router,
                  ok: s.gatewayWorking,
                  text:
                      '${s.station} – ${s.gatewayWorking ? 'Station gateway Healthy' : 'Station gateway Faulty'}',
                  bold: true,
                ),
                const SizedBox(height: 4),
                _StatusLine(
                  icon: Icons.lan,
                  ok: s.networkWorking,
                  text: s.networkWorking ? 'Network Healthy' : 'Network Faulty',
                ),
                const SizedBox(height: 10),
                ...s.iots.map((iot) => _IotRow(iot)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _StatusLine extends StatelessWidget {
  final IconData icon;
  final bool ok;
  final String text;
  final bool bold;
  const _StatusLine({
    required this.icon,
    required this.ok,
    required this.text,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: ok ? AppColors.healthy : AppColors.failure),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// IoT icon, asset number and one dot per sensor.
class _IotRow extends StatelessWidget {
  final IotHealth iot;
  const _IotRow(this.iot);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 8),
      child: Row(
        children: [
          Tooltip(
            message: iot.working ? 'IoT Healthy' : 'IoT Faulty',
            child: Icon(
              Icons.memory,
              size: 18,
              color: iot.working ? AppColors.healthy : AppColors.failure,
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 80,
            child: Text(iot.assetNumber, style: const TextStyle(fontSize: 12)),
          ),
          Expanded(
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: iot.sensors
                  .map(
                    (sensor) => Tooltip(
                      message:
                          '${sensor.name}: ${sensor.working ? 'Sensor Healthy' : 'Sensor Faulty'}',
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: sensor.working
                              ? AppColors.healthy
                              : AppColors.failure,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
