import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/filter_fields.dart';
import '../../../../core/widgets/search_filter.dart';
import '../../../../core/widgets/search_filter_sheet.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/bloc/auth_context.dart';
import '../../domain/entities/performance.dart';
import '../bloc/performance_bloc.dart';
import '../../../lookups/domain/entities/lookup_lists.dart';
import '../../../lookups/presentation/widgets/lookups_gate.dart';

/// Performance of RDPMS (§14, Annex D §15, Annex E §12, K01). Target > 60 %.
class PerformancePage extends StatelessWidget {
  const PerformancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Performance of RDPMS'),
          actions: [
            if (context.watchRole().canEnterActualFailures)
              TextButton.icon(
                onPressed: () => context.push(RouteNames.actualFailures),
                icon: const Icon(Icons.add_task),
                label: const Text('Actual Failure entry'),
              ),
          ],
        ),
        body: LookupsGate(
          kinds: LookupKind.places,
          // Built after the search lists: the starting zone / division may
          // come from them.
          child: Builder(
            builder: (context) => BlocProvider(
              create: (_) => sl<PerformanceBloc>(),
              child: _PerformanceView(
                start: SearchFilter.start(Jurisdiction.of(context), days: 30),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PerformanceView extends StatefulWidget {
  /// The user's starting filter (last 30 days).
  final SearchFilter start;
  const _PerformanceView({required this.start});

  @override
  State<_PerformanceView> createState() => _PerformanceViewState();
}

class _PerformanceViewState extends State<_PerformanceView> {
  /// Applied on Search; null = [_PerformanceView.start].
  SearchFilter? _filter;

  static final _fields = [FilterFields.alertSource()];

  @override
  void initState() {
    super.initState();
    _load(widget.start);
  }

  void _search(SearchFilter filter) {
    setState(() => _filter = filter);
    _load(filter);
  }

  void _load(SearchFilter filter) => context.read<PerformanceBloc>().add(
    PerformanceRequested(SearchFilterRequest.fromFilter(filter)),
  );

  Widget _pct(double v) => Text(
    '${v.toStringAsFixed(2)}%',
    style: TextStyle(
      color: v > 60 ? AppColors.healthy : AppColors.failure,
      fontWeight: FontWeight.w700,
    ),
  );

  /// Overall % over all rows: (T + PT) × 100 / total.
  static double _overall(
    List<Performance> rows,
    int Function(Performance) good,
    int Function(Performance) total,
  ) {
    final sumTotal = rows.fold<int>(0, (s, r) => s + total(r));
    if (sumTotal == 0) return 0;
    return rows.fold<int>(0, (s, r) => s + good(r)) * 100 / sumTotal;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PerformanceBloc>().state;
    final rows = state.rows;
    final monthWise = rows?.any((r) => r.month != null) ?? false;

    return ListView(
      children: [
        SearchFilterBar(
          filter: _filter ?? widget.start,
          reset: widget.start,
          fields: _fields,
          stationsCombined: true,
          monthWise: true,
          onSearch: _search,
        ),
        Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.loading) const AppLoader(),
              if (rows == null && !state.loading)
                EmptyState(state.error ?? 'No data', icon: Icons.error_outline),
              if (!state.loading && rows != null) ...[
                _KpiCard(
                  '% (T+PT) Failure alerts out of total failure alerts',
                  _overall(rows, (p) => p.failureTrue, (p) => p.failureAlerts),
                ),
                const SizedBox(height: 8),
                _KpiCard(
                  '% (T+PT) Predictive alerts out of total predictive alerts',
                  _overall(
                    rows,
                    (p) => p.predictiveTrue,
                    (p) => p.predictiveAlerts,
                  ),
                ),
                const SizedBox(height: 8),
                _KpiCard(
                  '% (T+PT) Failure alerts out of actual failures at station',
                  _overall(
                    rows,
                    (p) => p.actualAlerted,
                    (p) => p.actualFailures,
                  ),
                ),
                SectionTitle(
                  monthWise ? 'By month and station' : 'Station-wise',
                  trailing: const DownloadButton(),
                ),
                AppDataTable(
                  columns: [
                    if (monthWise) 'Month',
                    'Zone',
                    'Division',
                    'Station',
                    'Failure alert %',
                    'Predictive alert %',
                    'Actual failure %',
                  ],
                  rows: rows
                      .map(
                        (p) => <Object>[
                          if (monthWise) DateFormats.month(p.month ?? '---'),
                          p.zone,
                          p.division,
                          p.station,
                          _pct(p.failurePct),
                          _pct(p.predictivePct),
                          _pct(p.actualPct),
                        ],
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 8),
              const Text(
                'Target: > 60% for all three, 6 months after commissioning.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 4),
              const Text(
                'Alert source (Logic / AI/ML) narrows the first two; the third '
                'always counts alerts from both sources.',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final double value;
  const _KpiCard(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final ok = value > 60;
    final color = ok ? AppColors.healthy : AppColors.failure;
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
            const SizedBox(width: 12),
            Text(
              '${value.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
