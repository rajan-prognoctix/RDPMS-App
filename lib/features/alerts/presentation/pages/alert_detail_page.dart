import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/mock/mock_models.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/stale_data_note.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/bloc/auth_context.dart';
import '../../../connectivity/presentation/bloc/connectivity_context.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/alert_detail.dart';
import '../../domain/entities/repeat_alert.dart';
import '../bloc/alert_detail_bloc.dart';
import '../widgets/due_by_text.dart';
import '../widgets/feedback_sheet.dart';
import '../widgets/final_feedback_sheet.dart';
import '../../../connectivity/presentation/widgets/reload_when_online.dart';
import '../../../lookups/domain/entities/lookup_lists.dart';
import '../../../lookups/presentation/widgets/lookups_gate.dart';

/// Detailed technical information shown when an alert is tapped (Annex D §1,
/// D02). Layout: design M07 (mobile); fields: W04 (web).
class AlertDetailPage extends StatelessWidget {
  final String alertId;
  const AlertDetailPage({super.key, required this.alertId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AlertDetailBloc>()..add(AlertDetailRequested(alertId)),
      child: ReloadWhenOnline(
        onReconnect: (context) =>
            context.read<AlertDetailBloc>().add(AlertDetailRequested(alertId)),
        // The PT feedback drop-down lists the causes (B07). The page can be
        // opened from a push alert before the Alerts tab loaded them.
        child: const LookupsGate(
          kinds: {LookupKind.causes},
          wait: false,
          child: _AlertDetailView(),
        ),
      ),
    );
  }
}

class _AlertDetailView extends StatelessWidget {
  const _AlertDetailView();

  void _changeFeedback(BuildContext context, RdpmsAlert alert) {
    final bloc = context.read<AlertDetailBloc>();
    showFinalFeedbackSheet<AlertDetailBloc, AlertDetailState>(
      context,
      alert,
      title: 'Change feedback',
      bloc: bloc,
      status: (s) => s.feedbackStatus,
      error: (s) => s.actionError,
      onSave: (request) => bloc.add(AlertDetailFeedbackChanged(request)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlertDetailBloc>().state;
    final detail = state.detail;
    final canControl = context.watchRole().canControl;

    if (detail == null) {
      return SafeArea(
        top: false,
        child: Scaffold(
          appBar: AppBar(title: const Text('Alert details')),
          body: state.loading
              ? const AppLoader()
              : EmptyState(
                  state.error ?? 'Alert not found',
                  icon: Icons.error_outline,
                ),
        ),
      );
    }

    final a = detail.alert.toAlert();
    final canGiveFeedback = a.feedback == null && canControl;
    final online = context.watchIsOnline();
    // JE/SSE may change the feedback of a cleared alert (Annex D §6–7, D10).
    final canChange =
        context.watchCanReviewFeedback() && a.status == AlertStatus.cleared;

    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(title: const Text('Alert details')),
        body: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            if (state.error != null && state.loadedAt != null)
              StaleDataNote(loadedAt: state.loadedAt!),
            _SummaryCard(detail: detail),
            if (canChange) ...[
              const SizedBox(height: 10),
              _ChangeFeedbackCard(
                reviewOpen: detail.reviewOpen,
                onChange: online ? () => _changeFeedback(context, a) : null,
              ),
            ],
            const SizedBox(height: 10),
            _TechnicalCard(detail: detail),
            if (detail.heldBack.isNotEmpty) ...[
              const SizedBox(height: 10),
              _HeldBackCard(alerts: detail.heldBack),
            ],
            const SizedBox(height: 10),
            _EscalationCard(
              steps: detail.escalation,
              pending: a.status == AlertStatus.pending,
            ),
            const SizedBox(height: 10),
            _TrailCard(alert: a, trail: detail.trail),
          ],
        ),
        bottomNavigationBar: _BottomActions(
          showFeedback: canGiveFeedback,
          onTelemetry: () => context.go(RouteNames.telemetry),
          onFeedback: !online
              ? null
              : () {
                  final bloc = context.read<AlertDetailBloc>();
                  showFeedbackSheet<AlertDetailBloc, AlertDetailState>(
                    context,
                    a,
                    bloc: bloc,
                    status: (s) => s.feedbackStatus,
                    error: (s) => s.actionError,
                    onSubmit: (request) =>
                        bloc.add(AlertDetailFeedbackSubmitted(request)),
                  );
                },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Summary card: station · asset number, type badge, key–value rows.
// ---------------------------------------------------------------------------

class _SummaryCard extends StatelessWidget {
  final AlertDetail detail;
  const _SummaryCard({required this.detail});

  @override
  Widget build(BuildContext context) {
    final source = detail.alert;
    final a = source.toAlert();
    final change = source.change;
    final life = detail.remainingLifeDays;
    final by = detail.feedbackBy ?? source.maintainerName;
    final rows = <Widget>[
      _KvRow(
        label: 'Zone / Division / Station',
        value: Text('${a.zc} / ${a.dc} / ${a.sc}'),
      ),
      _KvRow(
        label: 'Asset',
        value: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '${source.assetTypeName} · '),
              TextSpan(text: a.assetNumberCode, style: AppTextStyles.mono),
            ],
          ),
        ),
      ),
      _KvRow(
        label: 'Incidence',
        value: Text(
          DateFormats.dateTime(a.incidence),
          style: AppTextStyles.mono,
        ),
      ),
      _KvRow(
        label: 'Cause',
        value: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              a.causeCode,
              style: AppTextStyles.mono,
              textAlign: TextAlign.end,
            ),
            if (a.causeDetail.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                a.causeDetail,
                style: AppTextStyles.caption,
                textAlign: TextAlign.end,
              ),
            ],
          ],
        ),
      ),
      _KvRow(
        label: 'Rectification',
        value: Text(
          a.rectification == null
              ? '-----'
              : DateFormats.dateTime(a.rectification!),
          style: AppTextStyles.mono,
        ),
      ),
      _KvRow(
        label: 'Duration',
        value: Text(
          DateFormats.duration(a.duration),
          style: AppTextStyles.mono,
        ),
      ),
      _KvRow(
        label: 'Sent up to',
        value: Text(EscalationLevel.fromCode(source.escalationLevel).label),
      ),
      if (life != null)
        _KvRow(
          label: 'Remaining useful life',
          value: Text('$life day${life == 1 ? '' : 's'} (AI/ML estimate)'),
        ),
      if (a.status == AlertStatus.pending)
        _KvRow(
          label: 'Feedback due by',
          value: DueByText(source.feedbackDueBy),
        ),
      _KvRow(
        label: 'Feedback',
        value: a.feedback == null
            ? const Text('---')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${a.feedback!.code} – ${a.feedback!.label}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (a.remarks != null)
                    Text(a.remarks!, textAlign: TextAlign.end),
                  Text(
                    '${by ?? '---'} · ${a.feedbackTime == null ? '---' : DateFormats.dateTime(a.feedbackTime!)}',
                    style: AppTextStyles.caption,
                    textAlign: TextAlign.end,
                  ),
                  if (change != null)
                    Text(
                      'Changed ${change.from} → ${change.to} by ${change.by}'
                      '${change.at == null ? '' : ' · ${DateFormats.dateTime(change.at!)}'}'
                      ': ${change.remarks}',
                      style: AppTextStyles.caption,
                      textAlign: TextAlign.end,
                    ),
                ],
              ),
      ),
      _KvRow(
        label: 'Status',
        value: Text(
          a.status.code,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: a.status == AlertStatus.cleared
                ? AppColors.healthy
                : AppColors.failure,
          ),
        ),
        last: true,
      ),
    ];

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMain,
                    ),
                    children: [
                      TextSpan(text: '${a.sc} · '),
                      TextSpan(
                        text: a.assetNumberCode,
                        style: AppTextStyles.mono.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              StatusBadge(text: a.type.code, color: alertTypeColor(a.type)),
            ],
          ),
          const SizedBox(height: 4),
          ...rows,
        ],
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  final String label;
  final Widget value;
  final bool last;
  const _KvRow({required this.label, required this.value, this.last = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.neutralSoft)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.kvLabel),
          const SizedBox(width: 10),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: DefaultTextStyle.merge(
                style: AppTextStyles.kvValue,
                textAlign: TextAlign.end,
                child: value,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Technical information at the time of alert: current curve + parameter tiles.
// ---------------------------------------------------------------------------

class _TechnicalCard extends StatelessWidget {
  final AlertDetail detail;
  const _TechnicalCard({required this.detail});

  @override
  Widget build(BuildContext context) {
    final params = detail.parameters;
    final trace = detail.trace;

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Technical information at the time of alert',
            style: AppTextStyles.cardTitle,
          ),
          // Current curve of the operation (point machines only).
          if (trace.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              detail.traceLabel ?? 'Current during operation',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 6),
            _CurrentChart(values: [for (final p in trace) p.value]),
          ],
          const SizedBox(height: 10),
          if (params.isEmpty)
            const Text(
              'No parameters recorded for this asset.',
              style: AppTextStyles.caption,
            )
          else
            LayoutBuilder(
              builder: (context, c) {
                const gap = 8.0;
                final w = (c.maxWidth - gap) / 2;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final p in params)
                      SizedBox(
                        width: w,
                        child: _ParamTile(p: p, value: detail.snapshot[p.code]),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _CurrentChart extends StatelessWidget {
  final List<double> values;
  const _CurrentChart({required this.values});

  @override
  Widget build(BuildContext context) {
    const height = 90.0;
    final max = values.fold<double>(0, (m, v) => v > m ? v : m);
    return Container(
      height: height,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final v in values)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: Container(
                  height: max == 0 ? 0 : (v / max) * (height - 6),
                  decoration: BoxDecoration(
                    // D02 sends no current limit, so bars are not marked red.
                    color: AppColors.primary,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One parameter at the time of the alert; the value is red when outside the
/// parameter's min / max.
class _ParamTile extends StatelessWidget {
  final AlertParameter p;

  /// Value from the snapshot; null when not recorded.
  final num? value;
  const _ParamTile({required this.p, required this.value});

  @override
  Widget build(BuildContext context) {
    final v = value;
    final valueColor = v != null && p.isOutOfLimit(v)
        ? AppColors.failure
        : AppColors.textMain;
    final text = v == null ? '--' : '$v';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            p.name,
            style: AppTextStyles.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            p.unit.isEmpty ? text : '$text ${p.unit}',
            style: AppTextStyles.mono.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          Text(
            p.code,
            style: AppTextStyles.mono.copyWith(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Escalation (Annex D §13), as sent by the server: state, first push, repeats
// and next repeat of every level.
// ---------------------------------------------------------------------------

class _EscalationCard extends StatelessWidget {
  final List<AlertEscalationStep> steps;
  final bool pending;
  const _EscalationCard({required this.steps, required this.pending});

  (String, Color) _state(AlertEscalationStep s) {
    if (s.sent) {
      return (
        'Sent',
        s.level == EscalationLevel.maintainer
            ? AppColors.neutral
            : AppColors.predictiveText,
      );
    }
    if (s.dueAt == null) return ('No time limit', AppColors.neutral);
    return pending
        ? ('Due', AppColors.primary)
        : ('Not needed', AppColors.healthy);
  }

  static String _at(DateTime? d) => d == null ? '---' : DateFormats.dateTime(d);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Alert escalation', style: AppTextStyles.cardTitle),
          const SizedBox(height: 4),
          if (steps.isEmpty)
            const Text(
              'No escalation details available.',
              style: AppTextStyles.caption,
            ),
          for (final s in steps)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.neutralSoft)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.level.label,
                          style: AppTextStyles.kvValue.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      StatusBadge(text: _state(s).$1, color: _state(s).$2),
                    ],
                  ),
                  if (s.recipients.isNotEmpty)
                    Text(s.recipients.join(', '), style: AppTextStyles.caption),
                  const SizedBox(height: 4),
                  Text(
                    'First push: ${_at(s.dueAt)}',
                    style: AppTextStyles.caption,
                  ),
                  Text(
                    'Repeats: ${s.repeatsSent}'
                    '${s.repeatHours == null ? '' : ' (every ${s.repeatHours} h)'}'
                    '  ·  Next: ${_at(s.nextAt)}',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            pending
                ? 'Repeats and pushes stop when feedback with remarks is given.'
                : 'Feedback given: no more repeats or pushes.',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

/// Alerts raised for the asset while this one was open: kept for records, not
/// sent to staff and not counted (Annex D §13.1).
class _HeldBackCard extends StatelessWidget {
  final List<HeldBackAlert> alerts;
  const _HeldBackCard({required this.alerts});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Alerts held back · ${alerts.length}',
            style: AppTextStyles.cardTitle,
          ),
          const SizedBox(height: 4),
          const Text(
            'Raised for this asset while this alert was open. Not sent to staff '
            'and not counted; kept for records.',
            style: AppTextStyles.caption,
          ),
          for (final h in alerts) ...[
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    h.at == null ? '---' : DateFormats.dateTime(h.at!),
                    style: AppTextStyles.mono.copyWith(fontSize: 12),
                  ),
                ),
                StatusBadge(
                  text: Alert.alertTypeOf(h.alertType).code,
                  color: alertTypeColor(Alert.alertTypeOf(h.alertType)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${h.causeDetail} (${h.causeCode})',
              style: AppTextStyles.caption,
            ),
            Text(
              'Alert source: ${Alert.sourceText(h.alertSource)}',
              style: AppTextStyles.caption,
            ),
          ],
        ],
      ),
    );
  }
}

/// JE/SSE change of the feedback or the maintainer's remarks (D10).
class _ChangeFeedbackCard extends StatelessWidget {
  final bool reviewOpen;

  /// Null while offline.
  final VoidCallback? onChange;
  const _ChangeFeedbackCard({required this.reviewOpen, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Change feedback (JE/SSE)',
            style: AppTextStyles.cardTitle,
          ),
          const SizedBox(height: 6),
          Text(
            reviewOpen
                ? 'PT / F feedback is waiting for the vendor remark or JE/SSE '
                      'review. Change it in Alerts → PT / F review.'
                : 'The maintainer cannot change feedback once given. JE/SSE can '
                      "change the feedback or the maintainer's remarks, with "
                      'own remarks.',
            style: AppTextStyles.caption,
          ),
          if (!reviewOpen) ...[
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: onChange,
              child: const Text('Change feedback'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Alert trail as sent by the server (D02), oldest first. The first entry
/// (alert raised) takes the alert type colour; "Feedback pending" is added
/// while no feedback is given.
class _TrailCard extends StatelessWidget {
  final RdpmsAlert alert;
  final List<TrailEntry> trail;
  const _TrailCard({required this.alert, required this.trail});

  @override
  Widget build(BuildContext context) {
    final a = alert;
    final steps = <_TrailStep>[
      for (var i = 0; i < trail.length; i++)
        _TrailStep(
          color: i == 0 ? alertTypeColor(a.type) : AppColors.primary,
          title: trail[i].at == null
              ? trail[i].text
              : DateFormats.dateTime(trail[i].at!),
          subtitle: [
            if (trail[i].at != null) trail[i].text,
            ?trail[i].by,
          ].join(' · '),
        ),
      if (a.feedback == null)
        const _TrailStep(
          color: AppColors.chipBorder,
          title: 'Feedback pending',
          subtitle: 'Attend the failure / prediction and give feedback.',
        ),
    ];

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Alert trail', style: AppTextStyles.cardTitle),
          const SizedBox(height: 10),
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            steps[i],
          ],
        ],
      ),
    );
  }
}

class _TrailStep extends StatelessWidget {
  final Color color;
  final String title;
  final String? subtitle;
  const _TrailStep({required this.color, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 9,
          height: 9,
          margin: const EdgeInsets.only(top: 5),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMain,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(subtitle!, style: AppTextStyles.caption),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom actions: Live telemetry + Give feedback (M07).
// ---------------------------------------------------------------------------

class _BottomActions extends StatelessWidget {
  final bool showFeedback;
  final VoidCallback onTelemetry;

  /// Null while offline: the button is shown disabled.
  final VoidCallback? onFeedback;
  const _BottomActions({
    required this.showFeedback,
    required this.onTelemetry,
    required this.onFeedback,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        10,
        AppSpacing.screen,
        AppSpacing.screen,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceMuted,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: onTelemetry,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textMain,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.chipBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Live telemetry',
                  style: TextStyle(fontSize: 15),
                ),
              ),
            ),
          ),
          if (showFeedback) ...[
            const SizedBox(width: 10),
            Expanded(
              child: GradientButton(
                label: 'Give feedback',
                onPressed: onFeedback,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
