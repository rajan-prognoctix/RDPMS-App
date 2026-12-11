import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/lookups/lookups.dart';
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
import '../../../../injection_container.dart';
import '../../domain/entities/parameter_def.dart';
import '../../domain/entities/telemetry_history.dart';
import '../bloc/telemetry_history_bloc.dart';
import '../widgets/asset_selector.dart';

/// Telemetry History (Annex E §8.2): parameter values for a selected duration
/// (G02, with names, units and limits from G03).
class TelemetryHistoryTab extends StatelessWidget {
  const TelemetryHistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TelemetryHistoryBloc>(),
      child: const _TelemetryHistoryView(),
    );
  }
}

class _TelemetryHistoryView extends StatefulWidget {
  const _TelemetryHistoryView();

  @override
  State<_TelemetryHistoryView> createState() => _TelemetryHistoryViewState();
}

class _TelemetryHistoryViewState extends State<_TelemetryHistoryView> {
  Asset _asset = Lookups.assets.first;
  String? _paramCode;
  DateTimeRange _range = defaultRange(2);
  bool _loaded = false;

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

  void _load() {
    context.read<TelemetryHistoryBloc>()
      ..add(TelemetryParametersRequested(_asset.assetTypeCode))
      ..add(TelemetryHistoryRequested(SearchFilterRequest(
        station: [_asset.sc],
        assetType: [_asset.assetTypeCode],
        assetNumber: [(station: _asset.sc, asset: _asset.assetNumberCode)],
        from: _range.start,
        to: _range.end,
      )));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TelemetryHistoryBloc>().state;
    final history = state.history;
    // G03 gives names, units and limits; G02's own list is the fallback.
    final allParams = state.parameters ?? history?.parameters ?? const <ParameterDef>[];
    final readings = history?.rows ?? const <TelemetryReading>[];
    // Only parameters with numeric readings can be plotted.
    final params = allParams
        .where((p) => readings.any((r) => double.tryParse(r.values[p.code] ?? '') != null))
        .toList();
    final param = params.where((p) => p.code == _paramCode).firstOrNull ?? params.firstOrNull;

    return ListView(
      children: [
        AssetSelector(
          selected: _asset,
          onChanged: (a) {
            setState(() {
              _asset = a;
              _paramCode = null;
            });
            _load();
          },
          trailing: [
            if (param != null)
              AppDropdown<ParameterDef>(
                label: 'Parameter',
                allowAll: false,
                value: param,
                items: params,
                itemLabel: (p) => p.code,
                onChanged: (p) => setState(() => _paramCode = p?.code),
              ),
            DateRangeButton(
              range: _range,
              onChanged: (r) {
                setState(() => _range = r);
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
              if (history == null && !state.loading)
                EmptyState(state.anyError ?? 'No data', icon: Icons.error_outline),
              if (!state.loading && history != null && param == null) const EmptyState('No readings in this period'),
              if (!state.loading && history != null && param != null) ..._content(param, readings),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _content(ParameterDef param, List<TelemetryReading> readings) {
    // Oldest first, as sent by G02.
    final points = [
      for (final r in readings)
        if (double.tryParse(r.values[param.code] ?? '') case final v?) (at: r.at, value: v),
    ];

    return [
      SectionTitle('${param.code} – ${param.name}', trailing: const DownloadButton()),
      Card(
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: SimpleLineChart(
            values: points.map((p) => p.value).toList(),
            unit: param.unit,
            color: AppColors.primary,
            thresholds: [
              if (param.maxValue != null) ChartThreshold(param.maxValue!, 'Max safe', AppColors.predictive),
              if (param.minValue != null) ChartThreshold(param.minValue!, 'Min safe', AppColors.predictive),
              if (param.minFailValue != null) ChartThreshold(param.minFailValue!, 'Min fail', AppColors.failure),
            ],
          ),
        ),
      ),
      const SectionTitle('Readings'),
      AppDataTable(
        columns: ['Date & Time', '${param.code} (${param.unit})'],
        // Newest first in the table.
        rows: points.reversed
            .take(12)
            .map((p) => <Object>[p.at == null ? '—' : DateFormats.dateTime(p.at!), p.value.toString()])
            .toList(),
      ),
    ];
  }
}
