import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/filter_bar.dart';
import '../../../../injection_container.dart';
import '../bloc/health_summary_bloc.dart';

/// RDPMS Health Summary (Annex E §9.2): % availability for selected duration
/// (Annex D §16), from H03.
class HealthSummaryTab extends StatelessWidget {
  const HealthSummaryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HealthSummaryBloc>(),
      child: const _HealthSummaryView(),
    );
  }
}

class _HealthSummaryView extends StatefulWidget {
  const _HealthSummaryView();

  @override
  State<_HealthSummaryView> createState() => _HealthSummaryViewState();
}

class _HealthSummaryViewState extends State<_HealthSummaryView> {
  DateTimeRange _range = defaultRange(1);
  bool _started = false;

  String _p(double v) => '${v.toStringAsFixed(1)}%';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // FilterBar reports a restricted jurisdiction itself; otherwise load all here.
    if (!_started) {
      _started = true;
      if (!Jurisdiction.of(context).isRestricted) _search(const LocationFilter());
    }
  }

  void _search(LocationFilter location) => context.read<HealthSummaryBloc>().add(
        HealthSummaryRequested(
          SearchFilterRequest.fromLocation(location, from: _range.start, to: _range.end),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HealthSummaryBloc>().state;
    final rows = state.rows;

    return ListView(
      children: [
        FilterBar(
          extraFilters: [DateRangeButton(range: _range, onChanged: (r) => setState(() => _range = r))],
          onSearch: _search,
        ),
        Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle('Availability', trailing: DownloadButton()),
              if (state.loading) const AppLoader(),
              if (rows == null && !state.loading)
                EmptyState(state.error ?? 'No data', icon: Icons.error_outline),
              if (!state.loading && rows != null)
                AppDataTable(
                  columns: const ['Station', 'Asset Type', 'Sensors', '% Avail.', 'IoTs', '% Avail.', 'Network', '% Avail.', 'Stn GW', '% Avail.'],
                  rows: rows
                      .map((h) => <Object>[
                            h.station, h.assetTypeName,
                            h.sensors, _p(h.sensorPct),
                            h.iots, _p(h.iotPct),
                            h.network, _p(h.networkPct),
                            h.gateways, _p(h.gatewayPct),
                          ])
                      .toList(),
                ),
              const SizedBox(height: 12),
              const Card(
                child: Padding(
                  padding: AppSpacing.cardPadding,
                  child: Text(
                    'Availability of sensors = Σ healthy time of each sensor ÷ (number of sensors × duration). '
                    'Same formula for IoT, station gateway and network.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
