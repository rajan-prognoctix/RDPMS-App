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
import '../../domain/entities/alert_detail.dart';
import '../bloc/alert_detail_bloc.dart';
import '../widgets/feedback_sheet.dart';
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

    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(title: const Text('Alert details')),
        body: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            if (state.error != null && state.loadedAt != null)
              StaleDataNote(loadedAt: state.loadedAt!),
            _SummaryCard(alert: a, assetTypeName: detail.alert.assetTypeName),
            const SizedBox(height: 10),
            _EscalationCard(alert: a),
            const SizedBox(height: 10),
            _TechnicalCard(detail: detail),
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
  final RdpmsAlert alert;
  final String assetTypeName;
  const _SummaryCard({required this.alert, required this.assetTypeName});

  @override
  Widget build(BuildContext context) {
    final a = alert;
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
              TextSpan(text: '$assetTypeName · '),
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
              ? '---'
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
        label: 'Escalated to',
        value: Text(
          a.isEscalated ? a.escalatedToText : 'Not escalated',
          textAlign: TextAlign.end,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: a.isEscalated
                ? AppColors.predictiveText
                : AppColors.textMuted,
          ),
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
// Alert trail: raised → acknowledged → feedback → cleared.
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Escalation to higher authorities (Annex D §13.3): every level of the chain,
// sent (with time), due next, or not reached / stopped by feedback.
// ---------------------------------------------------------------------------

class _EscalationCard extends StatelessWidget {
  final RdpmsAlert alert;
  const _EscalationCard({required this.alert});

  @override
  Widget build(BuildContext context) {
    final a = alert;
    final sent = {for (final e in a.escalations) e.level: e.sentAt};
    final next = a.nextEscalation;
    final stopped = a.feedback != null || a.status == AlertStatus.cleared;

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Escalation', style: AppTextStyles.cardTitle),
              ),
              StatusBadge(
                text: a.isEscalated ? 'Escalated' : 'Not escalated',
                color: a.isEscalated
                    ? AppColors.predictive
                    : AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: 4),
          // First push goes to the station maintainer when the alert is raised
          // (Annex D §13.2); the levels below are escalations (§13.3).
          _KvRow(
            label: 'Maintainer',
            value: _status('Maintainer', a.incidence, next, stopped),
          ),
          for (var i = 0; i < escalationSchedule.length; i++)
            _KvRow(
              label: escalationSchedule[i].level,
              last: i == escalationSchedule.length - 1,
              value: _status(
                escalationSchedule[i].level,
                sent[escalationSchedule[i].level],
                next,
                stopped,
              ),
            ),
          if (stopped && a.isEscalated) ...[
            const SizedBox(height: 6),
            const Text(
              'Escalation stopped after feedback was given.',
              style: AppTextStyles.caption,
            ),
          ],
        ],
      ),
    );
  }

  Widget _status(
    String level,
    DateTime? sentAt,
    AlertEscalation? next,
    bool stopped,
  ) {
    if (sentAt != null) {
      return Text.rich(
        TextSpan(
          children: [
            const TextSpan(
              text: 'Sent  ',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.predictiveText,
              ),
            ),
            TextSpan(
              text: DateFormats.dateTime(sentAt),
              style: AppTextStyles.mono,
            ),
          ],
        ),
      );
    }
    if (next != null && next.level == level) {
      return Text.rich(
        TextSpan(
          children: [
            const TextSpan(
              text: 'Due  ',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
              ),
            ),
            TextSpan(
              text: DateFormats.dateTime(next.sentAt),
              style: AppTextStyles.mono,
            ),
          ],
        ),
      );
    }
    return Text(
      stopped ? 'Not needed' : 'Not reached',
      style: const TextStyle(color: AppColors.textMuted),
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
          subtitle: trail[i].at == null ? null : trail[i].text,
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
