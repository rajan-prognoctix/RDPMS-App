import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/jurisdiction.dart';
import '../../../../core/mock/mock_models.dart';
import '../../../../core/network/search_filter_request.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/filter_fields.dart';
import '../../../../core/widgets/report_charts.dart';
import '../../../../core/widgets/search_filter.dart';
import '../../../../core/widgets/search_filter_sheet.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/alert.dart';
import '../bloc/alert_history_bloc.dart';

/// The server sends at most this many alerts (D05).
const _maxRows = 500;

/// Alert History (Annex E §7.2): all alerts for selected duration & fields (D05).
class AlertHistoryTab extends StatelessWidget {
  const AlertHistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final start = SearchFilter.start(Jurisdiction.of(context), days: 30);
    return BlocProvider(
      create: (_) => sl<AlertHistoryBloc>()..add(AlertHistoryRequested(SearchFilterRequest.fromFilter(start))),
      child: _AlertHistoryView(start: start),
    );
  }
}

class _AlertHistoryView extends StatefulWidget {
  /// The user's starting filter (last 30 days).
  final SearchFilter start;
  const _AlertHistoryView({required this.start});

  @override
  State<_AlertHistoryView> createState() => _AlertHistoryViewState();
}

class _AlertHistoryViewState extends State<_AlertHistoryView> {
  /// Applied on Search; null = [_AlertHistoryView.start].
  SearchFilter? _filter;

  String _view = 'List';

  /// Filters of Alert History (Annex E p.168, design W05): Alert type, Alert
  /// source (§13.8), Asset type, Asset number, Cause, Alert status, Alert feedback, From / To.
  static final _fields = [
    FilterFields.alertType(),
    FilterFields.alertSource(),
    FilterFields.assetType(),
    FilterFields.assetNumber(),
    FilterFields.cause(),
    FilterFields.alertStatus(),
    FilterFields.feedback(),
  ];

  void _search(SearchFilter filter) {
    setState(() => _filter = filter);
    // D05 has no month-wise reply: it only groups the Bar / Graph views.
    context.read<AlertHistoryBloc>().add(
      AlertHistoryRequested(
        SearchFilterRequest.fromFilter(filter.copyWith(monthWise: false)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlertHistoryBloc>().state;
    // Newest first, as sent by the server.
    final alerts = state.alerts;
    final monthWise = (_filter ?? widget.start).monthWise;

    return ListView(
      children: [
        SearchFilterBar(
          filter: _filter ?? widget.start,
          reset: widget.start,
          fields: _fields,
          monthWise: true,
          onSearch: _search,
        ),
        Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.loading) const AppLoader(),
              if (alerts == null && !state.loading)
                EmptyState(state.error ?? 'No data', icon: Icons.error_outline),
              if (!state.loading && alerts != null) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: ViewToggle(
                    options: const ['List', 'Bar', 'Graph'],
                    selected: _view,
                    onChanged: (v) => setState(() => _view = v),
                  ),
                ),
                SectionTitle(
                  _view == 'List'
                      ? '${alerts.length}${alerts.length >= _maxRows ? '+' : ''} alerts'
                      : 'Alerts per ${monthWise ? 'month' : 'day'}',
                  trailing: const DownloadButton(),
                ),
                if (alerts.isEmpty) const EmptyState('No alerts in this period'),
                if (_view == 'List')
                  ...alerts.map((a) => _HistoryTile(alert: a))
                else if (alerts.isNotEmpty)
                  AppCard(
                    margin: EdgeInsets.zero,
                    child: _HistoryChart(
                      alerts: alerts,
                      monthWise: monthWise,
                      bars: _view == 'Bar',
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Failure and predictive alerts per day (or month) of incidence, oldest first.
/// Days without alerts are left out.
class _HistoryChart extends StatelessWidget {
  final List<Alert> alerts;
  final bool monthWise;
  final bool bars;
  const _HistoryChart({
    required this.alerts,
    required this.monthWise,
    required this.bars,
  });

  String _period(DateTime d) => monthWise
      ? DateFormats.month('${d.year}-${d.month}')
      : DateFormats.date(d).replaceFirst('/${d.year}', '/${d.year % 100}');

  @override
  Widget build(BuildContext context) {
    final sorted = [...alerts]
      ..sort((a, b) => a.incidence.compareTo(b.incidence));
    final failure = <String, double>{};
    final predictive = <String, double>{};
    for (final a in sorted) {
      final key = _period(a.incidence);
      final isFailure = Alert.alertTypeOf(a.alertType) == AlertType.failure;
      failure[key] = (failure[key] ?? 0) + (isFailure ? 1 : 0);
      predictive[key] = (predictive[key] ?? 0) + (isFailure ? 0 : 1);
    }
    final labels = failure.keys.toList();
    final series = [
      ChartSeries(
        label: 'Failure',
        color: AppColors.failure,
        values: failure.values.toList(),
      ),
      ChartSeries(
        label: 'Predictive',
        color: AppColors.predictive,
        values: predictive.values.toList(),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (bars)
          ReportStackedBars(labels: labels, series: series)
        else
          ReportLineChart(labels: labels, series: series),
        if (alerts.length >= _maxRows) ...[
          const SizedBox(height: 8),
          const Text('First $_maxRows alerts only.', style: AppTextStyles.caption),
        ],
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final Alert alert;
  const _HistoryTile({required this.alert});

  @override
  Widget build(BuildContext context) {
    final a = alert.toAlert();
    final change = alert.change;
    final maintainer = [
      alert.maintainerName,
      alert.maintainerDesignation,
      alert.maintainerMobile,
    ].nonNulls.join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(RouteNames.alertDetail(a.id)),
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${a.zc} / ${a.dc} / ${a.sc}  ·  ${a.assetNumberCode}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  StatusBadge(text: a.type.code, color: alertTypeColor(a.type)),
                ],
              ),
              const SizedBox(height: 2),
              Text(alert.assetTypeName, style: AppTextStyles.caption),
              const SizedBox(height: 4),
              Text(
                a.causeCode,
                style: TextStyle(
                  color: alertTypeColor(a.type),
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (a.causeDetail.isNotEmpty)
                Text(a.causeDetail, style: AppTextStyles.caption),
              const SizedBox(height: 6),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  _kv('Alert source', Alert.sourceText(alert.alertSource)),
                  _kv('Incidence', DateFormats.dateTime(a.incidence)),
                  _kv(
                    'Rectified',
                    a.rectification == null
                        ? '-----'
                        : DateFormats.dateTime(a.rectification!),
                  ),
                  _kv('Duration', DateFormats.duration(a.duration)),
                  _kv('Status', a.status.code),
                  _kv(
                    'Feedback',
                    '${a.effectiveFeedback?.code ?? '---'}'
                        '${change == null ? '' : ' (changed from ${change.from} by ${change.by})'}',
                  ),
                  _kv(
                    'Feedback time',
                    a.feedbackTime == null
                        ? '---'
                        : DateFormats.dateTime(a.feedbackTime!),
                  ),
                  _kv('Maintainer', maintainer.isEmpty ? '---' : maintainer),
                ],
              ),
              if (a.remarks != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Remarks: ${a.remarks}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
              if (change != null && change.remarks.isNotEmpty)
                Text(
                  'JE/SSE: ${change.remarks}',
                  style: AppTextStyles.caption,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(String k, String v) => RichText(
    text: TextSpan(
      style: const TextStyle(fontSize: 12, color: Colors.black87),
      children: [
        TextSpan(
          text: '$k: ',
          style: const TextStyle(color: AppColors.neutral),
        ),
        TextSpan(
          text: v,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );
}
