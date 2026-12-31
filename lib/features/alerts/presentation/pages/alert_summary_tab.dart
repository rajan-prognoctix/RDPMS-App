import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_data_table.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/filter_fields.dart';
import '../../../../core/widgets/report_charts.dart';
import '../../../../core/widgets/search_filter.dart';
import '../../../../core/widgets/search_filter_sheet.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/alert_summary_row.dart';
import '../bloc/alert_summary_bloc.dart';

/// Rows shown in the Bar, Pie and Graph views.
const _maxCharted = 20;

/// Alert Summary (Annex E §7.3): count of total & true alerts for cleared
/// alerts (D06). The server groups the rows; a combined column shows "-----".
class AlertSummaryTab extends StatelessWidget {
  const AlertSummaryTab({super.key});

  @override
  Widget build(BuildContext context) {
    // As on the web: Alert source, Asset number and Cause start combined.
    final start = SearchFilter.start(Jurisdiction.of(context), days: 30)
        .copyWith(
          picks: const {
            FilterFields.alertSourceKey: Pick.combinedAll,
            FilterFields.assetNumberKey: Pick.combinedAll,
            FilterFields.causeKey: Pick.combinedAll,
          },
        );
    return BlocProvider(
      create: (_) => sl<AlertSummaryBloc>()..add(AlertSummaryRequested(SearchFilterRequest.fromFilter(start))),
      child: _AlertSummaryView(start: start),
    );
  }
}

class _AlertSummaryView extends StatefulWidget {
  /// The user's starting filter (last 30 days).
  final SearchFilter start;
  const _AlertSummaryView({required this.start});

  @override
  State<_AlertSummaryView> createState() => _AlertSummaryViewState();
}

class _AlertSummaryViewState extends State<_AlertSummaryView> {
  /// Applied on Search; null = [_AlertSummaryView.start].
  SearchFilter? _filter;
  String _view = 'Table';

  /// Filters of Alert Summary (Annex E p.169, design W06): no Alert feedback
  /// filter. "-----" adds the items of that column together.
  static final _fields = [
    FilterFields.alertType(combined: true),
    FilterFields.alertSource(combined: true),
    FilterFields.assetType(combined: true),
    FilterFields.assetNumber(combined: true),
    FilterFields.cause(combined: true),
  ];

  void _search(SearchFilter filter) {
    setState(() => _filter = filter);
    context.read<AlertSummaryBloc>().add(AlertSummaryRequested(SearchFilterRequest.fromFilter(filter)));
  }

  /// "PREDICTIVE" → "Predictive"; "-----" stays as it is.
  static String _alertTypeText(String code) => switch (code) {
        'FAILURE' => 'Failure',
        'PREDICTIVE' => 'Predictive',
        _ => code,
      };

  /// "Dec-26 · PRYJ · Point Machine": the fields that are not combined.
  static String _label(AlertSummaryRow r) {
    final parts = [
      if (r.month != null) DateFormats.month(r.month!),
      r.station,
      r.assetTypeName,
      r.assetNumber,
      r.cause,
      _alertTypeText(r.alertType),
      if (r.alertSource != null) Alert.sourceText(r.alertSource),
    ].where((p) => p.isNotEmpty && p != kCombined);
    return parts.isEmpty ? 'All' : parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlertSummaryBloc>().state;
    final rows = state.rows;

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
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            10,
            AppSpacing.screen,
            0,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: ViewToggle(
              options: const ['Table', 'Bar', 'Pie', 'Graph'],
              selected: _view,
              onChanged: (v) => setState(() => _view = v),
            ),
          ),
        ),
        Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.loading) const AppLoader(),
              if (rows == null && !state.loading)
                EmptyState(state.error ?? 'No data', icon: Icons.error_outline),
              if (!state.loading && rows != null) ..._results(rows),
            ],
          ),
        ),
      ],
    );
  }

  /// Totals card, then the rows as a table or bars.
  List<Widget> _results(List<AlertSummaryRow> rows) {
    // Totals of all cleared alerts in the result (same set as the rows).
    final totalCleared = rows.fold(0, (sum, r) => sum + r.total);
    final totalT = rows.fold(0, (sum, r) => sum + r.trueCount);
    final totalPt = rows.fold(0, (sum, r) => sum + r.partlyTrue);
    final monthWise = rows.any((r) => r.month != null);
    // Charts show the first rows only, as on the web.
    final charted = rows.take(_maxCharted).toList();

    return [
      _TotalsCard(cleared: totalCleared, t: totalT, pt: totalPt),
      const SizedBox(height: 12),
      const SectionTitle(
        'Cleared alerts (maintenance "M" excluded)',
        trailing: DownloadButton(),
      ),
      if (_view == 'Table')
        AppDataTable(
          columns: [
            if (monthWise) 'Month',
            'Zone',
            'Division',
            'Station',
            'Alert Type',
            'Alert Source',
            'Asset Type',
            'Asset No.',
            'Cause',
            'Total',
            'True',
            'Partially True',
            '% (T+PT)',
          ],
          rows: rows
              .map(
                (r) => <Object>[
                  if (monthWise) DateFormats.month(r.month ?? '---'),
                  r.zone,
                  r.division,
                  r.station,
                  _alertTypeText(r.alertType),
                  Alert.sourceText(r.alertSource),
                  r.assetTypeName,
                  r.assetNumber,
                  r.cause,
                  r.total,
                  r.trueCount,
                  r.partlyTrue,
                  '${r.percent.toStringAsFixed(1)}%',
                ],
              )
              .toList(),
        )
      else if (rows.isEmpty)
        const EmptyState('No cleared alerts in this period')
      else if (_view == 'Pie')
        AppCard(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Share of total alerts',
                style: AppTextStyles.cardTitle,
              ),
              const SizedBox(height: 12),
              ReportPieChart(values: _totals(charted)),
            ],
          ),
        )
      else if (_view == 'Graph')
        AppCard(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '% (True + Partially True)',
                style: AppTextStyles.cardTitle,
              ),
              ReportLineChart(
                labels: charted.map(_label).toList(),
                percent: true,
                series: [
                  ChartSeries(
                    label: '% (T + PT)',
                    color: AppColors.primary,
                    values: [for (final r in charted) r.percent],
                  ),
                ],
              ),
            ],
          ),
        )
      else
        ...charted.map(
          (r) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _label(r),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: r.percent / 100,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(5),
                    color: r.percent >= 60 ? AppColors.healthy : AppColors.failure,
                    backgroundColor: AppColors.surfaceMuted,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${r.percent.toStringAsFixed(1)}% true / partially true of ${r.total}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      if (_view != 'Table' && rows.length > _maxCharted) ...[
        const SizedBox(height: 8),
        const Text(
          'Charts show the first $_maxCharted rows.',
          style: AppTextStyles.caption,
        ),
      ],
    ];
  }

  /// Total alerts per label; rows with the same label are added together.
  static Map<String, double> _totals(List<AlertSummaryRow> rows) {
    final totals = <String, double>{};
    for (final r in rows) {
      totals.update(_label(r), (v) => v + r.total, ifAbsent: () => r.total.toDouble());
    }
    return totals;
  }
}

class _TotalsCard extends StatelessWidget {
  final int cleared;
  final int t;
  final int pt;

  const _TotalsCard({required this.cleared, required this.t, required this.pt});

  @override
  Widget build(BuildContext context) {
    final truePt = t + pt;
    final pct = cleared == 0 ? null : truePt / cleared * 100;

    return Row(
      children: [
        CounterChip(label: 'Cleared', count: cleared, color: AppColors.navy),
        const SizedBox(width: 8),
        CounterChip(label: 'T + PT', count: truePt, color: AppColors.healthy),
        const SizedBox(width: 8),
        CounterChip(
          label: '% (T + PT)',
          count: 0,
          value: pct == null ? '--' : '${pct.toStringAsFixed(1)}%',
          color: pct == null || pct >= 60 ? AppColors.healthy : AppColors.failure,
        ),
      ],
    );
  }
}
