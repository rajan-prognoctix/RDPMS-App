import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/lookups/lookups.dart';
import '../../../../core/mock/mock_data.dart';
import '../../../../core/mock/mock_models.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/simple_line_chart.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/parameter_def.dart';
import '../../domain/entities/telemetry_history.dart';
import '../bloc/telemetry_live_bloc.dart';
import '../widgets/asset_selector.dart';
import '../../../connectivity/presentation/widgets/reload_when_online.dart';
import '../../../../core/widgets/stale_data_note.dart';

/// Telemetry Live (Annex E §8.1, Annex G): live parameters of the selected asset (G01).
class TelemetryLiveTab extends StatelessWidget {
  const TelemetryLiveTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TelemetryLiveBloc>(),
      child: const _TelemetryLiveView(),
    );
  }
}

class _TelemetryLiveView extends StatefulWidget {
  const _TelemetryLiveView();

  @override
  State<_TelemetryLiveView> createState() => _TelemetryLiveViewState();
}

class _TelemetryLiveViewState extends State<_TelemetryLiveView> {
  Asset _asset = Lookups.assets.first;
  String _view = 'Table';
  bool _loaded = false;

  bool get _isPoint => _asset.assetTypeCode == 'EOP';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final allowed = firstAllowedAsset(context, _asset);
    if (!_loaded || allowed != _asset) {
      _asset = allowed;
      _loaded = true;
      _load();
    }
  }

  /// G01 for the selected asset; in the Graph view also G02 for the last 60 min
  /// (the point machine graph is the 20 ms current signature instead).
  void _load() {
    final now = DateTime.now();
    final needTrend = _view == 'Graph' && !_isPoint;
    context.read<TelemetryLiveBloc>().add(
      TelemetryLiveRequested(
        _request(),
        trend: needTrend
            ? _request(from: now.subtract(const Duration(minutes: 60)), to: now)
            : null,
      ),
    );
  }

  SearchFilterRequest _request({DateTime? from, DateTime? to}) =>
      SearchFilterRequest(
        zone: [_asset.zc],
        division: [_asset.dc],
        station: [_asset.sc],
        assetType: [_asset.assetTypeCode],
        assetNumber: [(station: _asset.sc, asset: _asset.assetNumberCode)],
        from: from,
        to: to,
      );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TelemetryLiveBloc>().state;
    final live = state.live;
    final row =
        live?.rows
            .where(
              (r) =>
                  r.station == _asset.sc &&
                  r.assetNumber == _asset.assetNumberCode,
            )
            .firstOrNull ??
        live?.rows.firstOrNull;

    return ReloadWhenOnline(
      // Back online: reload with the current filter.
      onReconnect: (_) => _load(),
      child: ListView(
        children: [
          AssetSelector(
            selected: _asset,
            onChanged: (a) {
              setState(() => _asset = a);
              _load();
            },
            trailing: [
              ViewToggle(
                options: const ['Table', 'Graph'],
                selected: _view,
                onChanged: (v) {
                  setState(() => _view = v);
                  _load();
                },
              ),
            ],
          ),
          Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.loading) const AppLoader(),
                if (live == null && !state.loading)
                  EmptyState(
                    state.error ?? 'No data',
                    icon: Icons.error_outline,
                  ),
                if (!state.loading &&
                    state.error != null &&
                    state.loadedAt != null)
                  StaleDataNote(loadedAt: state.loadedAt!),
                if (!state.loading && live != null && row == null)
                  const EmptyState('No data for this asset'),
                if (!state.loading && live != null && row != null) ...[
                  Card(
                    child: ListTile(
                      title: Text(
                        '${_asset.zc} / ${_asset.dc} / ${row.station}  ·  ${row.assetNumber}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${Lookups.assetTypeName(row.assetTypeCode)} · Make ${_asset.make}\n'
                        'As on ${DateFormats.dateTime(row.updatedAt ?? DateTime.now())}',
                      ),
                      isThreeLine: true,
                      trailing: StatusBadge(
                        text: statusLabel(row.status),
                        color: statusColor(row.status),
                      ),
                    ),
                  ),
                  if (_view == 'Graph') ..._graph(live.parameters, state.trend),
                  const SectionTitle('Parameters (as per Annexure A)'),
                  AppDataTable(
                    columns: const [
                      'Parameter',
                      'Description',
                      'Value',
                      'Max safe',
                      'Min safe',
                      'Min fail',
                      'para_id',
                    ],
                    rows: live.parameters.map((p) {
                      final value = row.values[p.code] ?? '—';
                      return <Object>[
                        p.code,
                        p.name,
                        Text(
                          '$value ${p.unit}',
                          style: TextStyle(
                            color: statusColor(p.statusOf(value)),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        p.max ?? '—',
                        p.min ?? '—',
                        p.minFail ?? '—',
                        p.paraId ?? '—',
                      ];
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 8),
                const Text(
                  'Circuit view will be added with the station schematic (§11.9).',
                  style: TextStyle(fontSize: 11, color: Colors.black45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Point machine: motor current signature. Other assets: last 60 min of the
  /// first numeric parameter (G02).
  List<Widget> _graph(List<ParameterDef> parameters, TelemetryHistory? trend) {
    if (_isPoint) {
      return [
        const SectionTitle(
          'Motor current signature – last operation (20 ms samples)',
        ),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: SimpleLineChart(
              values: MockData.pointCurrentSignature(),
              unit: 'A',
              color: AppColors.primary,
            ),
          ),
        ),
      ];
    }
    if (trend == null) return const [AppLoader()];

    List<double> series(ParameterDef p) => trend.rows
        .map((r) => double.tryParse(r.values[p.code] ?? ''))
        .whereType<double>()
        .toList();
    final param = parameters.where((p) => series(p).isNotEmpty).firstOrNull;
    if (param == null) {
      return const [EmptyState('No numeric parameter to plot')];
    }

    return [
      SectionTitle('Last 60 min trend – ${param.code}'),
      Card(
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: SimpleLineChart(
            values: series(param),
            unit: param.unit,
            color: AppColors.healthy,
          ),
        ),
      ),
    ];
  }
}
