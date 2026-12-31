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
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/filter_fields.dart';
import '../../../../core/widgets/search_filter.dart';
import '../../../../core/widgets/search_filter_sheet.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/repeat_alert.dart';
import '../bloc/repeat_alerts_bloc.dart';

/// The server sends at most this many alerts (D11).
const _maxRows = 500;

/// Minutes as "hh:mm".
String _hhmm(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';

/// Repeat alerts — promptness of staff (Annex D §13.2, D11): how often an alert
/// was sent again, and to which level, before feedback with remarks was given.
class RepeatAlertsTab extends StatelessWidget {
  const RepeatAlertsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final start = SearchFilter.start(Jurisdiction.of(context), days: 30);
    return BlocProvider(
      create: (_) => sl<RepeatAlertsBloc>()
        ..add(RepeatAlertsRequested(SearchFilterRequest.fromFilter(start))),
      child: _RepeatAlertsView(start: start),
    );
  }
}

class _RepeatAlertsView extends StatefulWidget {
  /// The user's starting filter (last 30 days).
  final SearchFilter start;
  const _RepeatAlertsView({required this.start});

  @override
  State<_RepeatAlertsView> createState() => _RepeatAlertsViewState();
}

class _RepeatAlertsViewState extends State<_RepeatAlertsView> {
  /// Applied on Search; null = [_RepeatAlertsView.start].
  SearchFilter? _filter;
  String _view = 'List';
  bool _onlyRepeats = true;

  static final _fields = [
    FilterFields.alertType(),
    FilterFields.assetType(),
    FilterFields.assetNumber(),
  ];

  void _search(SearchFilter filter) {
    setState(() => _filter = filter);
    context.read<RepeatAlertsBloc>().add(
      RepeatAlertsRequested(SearchFilterRequest.fromFilter(filter)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RepeatAlertsBloc>().state;
    final alerts = state.alerts;

    return ListView(
      children: [
        SearchFilterBar(
          filter: _filter ?? widget.start,
          reset: widget.start,
          fields: _fields,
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
              if (!state.loading && alerts != null) ..._results(alerts),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _results(List<RepeatAlert> alerts) {
    final shown = _onlyRepeats
        ? alerts.where((a) => a.totalRepeats > 0).toList()
        : alerts;
    return [
      _Totals(alerts: alerts),
      const SizedBox(height: 12),
      Align(
        alignment: Alignment.centerLeft,
        child: ViewToggle(
          options: const ['List', 'Bar'],
          selected: _view,
          onChanged: (v) => setState(() => _view = v),
        ),
      ),
      if (_view == 'List') ...[
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          dense: true,
          value: _onlyRepeats,
          onChanged: (v) => setState(() => _onlyRepeats = v ?? true),
          title: const Text(
            'Only alerts with repeats',
            style: AppTextStyles.kvValue,
          ),
        ),
        SectionTitle(
          '${shown.length}${alerts.length >= _maxRows ? '+' : ''} alerts',
          trailing: const DownloadButton(),
        ),
        if (shown.isEmpty)
          EmptyState(
            _onlyRepeats
                ? 'No alert needed a repeat in this period'
                : 'No alerts in this period',
            icon: Icons.check_circle_outline,
          ),
        for (final a in shown) _RepeatCard(alert: a),
      ] else ...[
        const SectionTitle('Repeats per station and level'),
        _RepeatBars(alerts: alerts),
      ],
      const SizedBox(height: 8),
      const Text(
        'A repeat is the same alert sent again because feedback with remarks '
        'was not yet given. The first push to each level is not a repeat. '
        'Repeats are not counted in Alert Summary or Performance.',
        style: AppTextStyles.caption,
      ),
    ];
  }
}

/// Alerts in the period · needed repeats · repeats sent · average time to
/// feedback.
class _Totals extends StatelessWidget {
  final List<RepeatAlert> alerts;
  const _Totals({required this.alerts});

  @override
  Widget build(BuildContext context) {
    final withRepeats = alerts.where((a) => a.totalRepeats > 0).length;
    final repeats = alerts.fold(0, (sum, a) => sum + a.totalRepeats);
    final escalated = alerts
        .where((a) => a.reachedLevel != EscalationLevel.maintainer)
        .length;
    final cleared = alerts.where((a) => !a.isPending).toList();
    final average = cleared.isEmpty
        ? '---'
        : _hhmm(
            (cleared.fold(0, (sum, a) => sum + a.responseMinutes) /
                    cleared.length)
                .round(),
          );
    final percent = alerts.isEmpty
        ? '---'
        : '${(withRepeats * 100 / alerts.length).toStringAsFixed(1)}%';

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CounterChip(
                label: 'Alerts',
                count: alerts.length,
                color: AppColors.navy,
              ),
              const SizedBox(width: 8),
              CounterChip(
                label: 'Needed repeats',
                count: withRepeats,
                color: AppColors.predictiveText,
              ),
              const SizedBox(width: 8),
              CounterChip(
                label: 'Repeats sent',
                count: repeats,
                color: AppColors.failure,
              ),
            ],
          ),
          const SizedBox(height: 10),
          InfoRow('% that needed repeats', percent),
          InfoRow('Average time to feedback', '$average (hh:mm)'),
          InfoRow('Sent above maintainer', '$escalated'),
          InfoRow('Still pending', '${alerts.length - cleared.length}'),
        ],
      ),
    );
  }
}

/// One alert with its repeats per level; opens Alert details.
class _RepeatCard extends StatelessWidget {
  final RepeatAlert alert;
  const _RepeatCard({required this.alert});

  @override
  Widget build(BuildContext context) {
    final a = alert;
    final type = Alert.alertTypeOf(a.alertType);
    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      onTap: () => context.push(RouteNames.alertDetail(a.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${a.zone} / ${a.division} / ${a.station}  ·  ${a.assetNumber}',
                  style: AppTextStyles.cardTitle,
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(text: type.code, color: alertTypeColor(type)),
            ],
          ),
          const SizedBox(height: 4),
          Text(a.assetTypeName, style: AppTextStyles.caption),
          const Divider(height: 20),
          InfoRow(
            'Incidence',
            a.incidence == null ? '---' : DateFormats.dateTime(a.incidence!),
          ),
          InfoRow(
            'Alert feedback',
            a.feedbackAt == null ? '---' : DateFormats.dateTime(a.feedbackAt!),
          ),
          InfoRow(
            'Time to feedback',
            '${_hhmm(a.responseMinutes)}${a.isPending ? ' · still pending' : ''}',
            valueColor: a.isPending ? AppColors.predictiveText : null,
          ),
          InfoRow('Feedback by', a.maintainerName ?? '---'),
          InfoRow('Sent up to', a.reachedLevel.label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final l in EscalationLevel.values)
                _CountTag(label: l.label, count: a.repeats[l] ?? 0),
              _CountTag(
                label: 'Total repeats',
                count: a.totalRepeats,
                strong: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountTag extends StatelessWidget {
  final String label;
  final int count;
  final bool strong;
  const _CountTag({
    required this.label,
    required this.count,
    this.strong = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: strong ? AppColors.primarySoft : AppColors.neutralSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text.rich(
        TextSpan(
          text: '$label ',
          style: AppTextStyles.caption,
          children: [
            TextSpan(
              text: '$count',
              style: AppTextStyles.mono.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: count > 0 ? AppColors.textMain : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bar view: for each station, one bar per level, scaled to the highest count.
class _RepeatBars extends StatelessWidget {
  final List<RepeatAlert> alerts;
  const _RepeatBars({required this.alerts});

  @override
  Widget build(BuildContext context) {
    final byStation = <String, Map<EscalationLevel, int>>{};
    for (final a in alerts) {
      final counts = byStation.putIfAbsent(a.station, () => {});
      for (final l in EscalationLevel.values) {
        counts[l] = (counts[l] ?? 0) + (a.repeats[l] ?? 0);
      }
    }
    if (byStation.isEmpty) return const EmptyState('No alerts in this period');
    final highest = byStation.values
        .expand((counts) => counts.values)
        .fold(1, (m, n) => n > m ? n : m);

    return Column(
      children: [
        for (final e in byStation.entries)
          AppCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(e.key, style: AppTextStyles.cardTitle),
                const SizedBox(height: 6),
                for (final l in EscalationLevel.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 110,
                          child: Text(l.label, style: AppTextStyles.caption),
                        ),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: (e.value[l] ?? 0) / highest,
                            minHeight: 12,
                            color: AppColors.primary,
                            backgroundColor: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        SizedBox(
                          width: 36,
                          child: Text(
                            '${e.value[l] ?? 0}',
                            textAlign: TextAlign.end,
                            style: AppTextStyles.mono.copyWith(fontSize: 12),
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
