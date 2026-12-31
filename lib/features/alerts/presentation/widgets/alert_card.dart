import 'package:flutter/material.dart';

import '../../../../core/mock/mock_models.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/repeat_alert.dart';
import 'due_by_text.dart';

/// Live alert card (Annex G "Alert Live"): station + asset, date & time, cause_code,
/// Failure/Predictive badge, an Ack pill and round buttons T · PT · F · M
/// (remarks are entered in the feedback sheet; no separate Remark button).
class AlertCard extends StatelessWidget {
  /// The alert as sent by the server (D01).
  final Alert source;
  final VoidCallback onTap;
  final VoidCallback onAck;
  final ValueChanged<AlertFeedback?> onFeedback;

  /// Show Ack and T · PT · F · M. Only Station users have these control
  /// functions (§11.6); others see the alert read-only.
  final bool showActions;

  /// False while offline: Ack and T · PT · F · M are shown greyed out and
  /// can't be pressed (they need the server).
  final bool actionsEnabled;

  const AlertCard({
    super.key,
    required this.source,
    required this.onTap,
    required this.onAck,
    required this.onFeedback,
    this.showActions = true,
    this.actionsEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final alert = source.toAlert();
    final color = alertTypeColor(alert.type);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: color, width: 4)),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${alert.sc}  ${alert.assetNumberCode}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  StatusBadge(text: alert.type.code, color: color),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${source.zone} / ${source.division} · ${source.assetTypeName}',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 2),
              Text(
                '${DateFormats.date(alert.incidence)}   ${DateFormats.time(alert.incidence)}'
                '   ·   ${DateFormats.duration(alert.duration)}',
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(height: 6),
              Text(
                alert.causeCode,
                style: TextStyle(fontWeight: FontWeight.w600, color: color),
              ),
              _Details(source: source),
              if (showActions) ...[
                const SizedBox(height: 12),
                IgnorePointer(
                  ignoring: !actionsEnabled,
                  child: Opacity(
                    opacity: actionsEnabled ? 1 : 0.4,
                    child: Row(
                      children: [
                        _AckButton(
                          acknowledged: alert.acknowledged,
                          onTap: onAck,
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          color: AppColors.border,
                        ),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              for (final f in AlertFeedback.values)
                                _FeedbackButton(
                                  feedback: f,
                                  onTap: () => onFeedback(f),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ack: a pill, unlike the round feedback buttons. Filled primary until the
/// alert is acknowledged, then a green "Acked" label that can't be pressed again.
class _AckButton extends StatelessWidget {
  final bool acknowledged;
  final VoidCallback onTap;

  const _AckButton({required this.acknowledged, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: acknowledged
          ? const BorderSide(color: AppColors.healthy)
          : BorderSide.none,
    );
    return Material(
      shape: shape,
      color: acknowledged ? AppColors.healthySoft : AppColors.primary,
      child: InkWell(
        customBorder: shape,
        onTap: acknowledged ? null : onTap,
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                acknowledged ? Icons.check_circle : Icons.check,
                size: 18,
                color: acknowledged ? AppColors.healthy : Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                acknowledged ? 'Acked' : 'Ack',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: acknowledged ? AppColors.healthy : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round outlined T / PT / F / M button (Annex G Alert Live).
class _FeedbackButton extends StatelessWidget {
  final AlertFeedback feedback;
  final VoidCallback onTap;

  const _FeedbackButton({required this.feedback, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: feedback.label,
      child: Material(
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.chipBorder),
        ),
        color: Colors.white,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Center(
              child: Text(
                feedback.code,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppColors.textMain,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Server fields of the alert (web Alert Live columns): Zone / Division, asset
/// type, cause detail, rectification, highest level it was sent to (Annex D
/// §13) and when feedback is due (Annex D §6).
class _Details extends StatelessWidget {
  final Alert source;
  const _Details({required this.source});

  @override
  Widget build(BuildContext context) {
    final a = source;
    final level = EscalationLevel.fromCode(a.escalationLevel);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (a.causeDetail.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(a.causeDetail, style: AppTextStyles.caption),
        ],
        const SizedBox(height: 8),
        _row(
          'Rectification',
          Text(
            a.rectification == null
                ? '-----'
                : DateFormats.dateTime(a.rectification!),
            style: AppTextStyles.mono.copyWith(fontSize: 12),
          ),
        ),
        _row(
          'Sent up to',
          Text(
            level.label,
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: level == EscalationLevel.maintainer
                  ? AppColors.textMain
                  : AppColors.predictiveText,
            ),
          ),
        ),
        _row('Feedback due by', DueByText(a.feedbackDueBy, fontSize: 12)),
      ],
    );
  }

  Widget _row(String label, Widget value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 110, child: Text(label, style: AppTextStyles.caption)),
        Expanded(child: value),
      ],
    ),
  );
}
