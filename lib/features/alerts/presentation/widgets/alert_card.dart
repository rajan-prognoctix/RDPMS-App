import 'package:flutter/material.dart';

import '../../../../core/mock/mock_models.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formats.dart';
import '../../../../core/widgets/status_badge.dart';

/// Live alert card (Annex G "Alert Live"): station + asset, date & time, cause_code,
/// Failure/Predictive badge, an Ack pill and round buttons T · PT · F · M
/// (remarks are entered in the feedback sheet; no separate Remark button).
class AlertCard extends StatelessWidget {
  final RdpmsAlert alert;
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
    required this.alert,
    required this.onTap,
    required this.onAck,
    required this.onFeedback,
    this.showActions = true,
    this.actionsEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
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
                '${DateFormats.date(alert.incidence)}   ${DateFormats.time(alert.incidence)}'
                '   ·   ${DateFormats.duration(alert.duration)}',
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(height: 6),
              Text(
                alert.causeCode,
                style: TextStyle(fontWeight: FontWeight.w600, color: color),
              ),
              if (alert.isEscalated || alert.nextEscalation != null) ...[
                const SizedBox(height: 8),
                EscalationPill(alert: alert),
              ],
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

/// Escalation on the alert card (Annex D §13.3): every higher authority the
/// alert has already been pushed to, with the time, and the next one due if
/// feedback is still not given. Hidden when there is nothing to show.
class EscalationPill extends StatelessWidget {
  final RdpmsAlert alert;

  const EscalationPill({super.key, required this.alert});

  static String _when(DateTime d) {
    final now = DateTime.now();
    final sameDay =
        d.year == now.year && d.month == now.month && d.day == now.day;
    return sameDay ? DateFormats.time(d) : DateFormats.dateTime(d);
  }

  @override
  Widget build(BuildContext context) {
    final sent = alert.escalations;
    final next = alert.nextEscalation;
    if (sent.isEmpty && next == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: sent.isEmpty ? AppColors.neutralSoft : AppColors.predictiveSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.trending_up,
                size: 16,
                color: sent.isEmpty
                    ? AppColors.textMuted
                    : AppColors.predictiveText,
              ),
              const SizedBox(width: 6),
              Text(
                sent.isEmpty ? 'Not escalated yet' : 'Escalated to',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: sent.isEmpty
                      ? AppColors.textMuted
                      : AppColors.predictiveText,
                ),
              ),
            ],
          ),
          if (sent.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final e in sent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.predictive),
                    ),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: e.level,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: '  ${_when(e.sentAt)}'),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.predictiveText,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (next != null) ...[
            const SizedBox(height: 6),
            Text(
              'Next: ${next.level} at ${_when(next.sentAt)} if feedback is not given',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}
