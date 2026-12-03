import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/gradient_button.dart';

class PushAlertDialog extends StatelessWidget {
  final RemoteMessage message;
  final VoidCallback onView;

  const PushAlertDialog({super.key, required this.message, required this.onView});

  @override
  Widget build(BuildContext context) {
    final data = message.data;
    final type = data['alert_type_code'] as String?;

    final color = switch (type) {
      'Failure' => AppColors.failure,
      'Predictive' => AppColors.predictiveText,
      _ => AppColors.primary,
    };
    final icon = type == 'Predictive' ? Icons.warning_amber_outlined : Icons.error_outline;

    final title = message.notification?.title ?? (type != null ? '$type alert' : 'RDPMS');
    final body = message.notification?.body;
    final place = [data['sc'], data['asset_number_code']].whereType<String>().join(' · ');
    final cause = data['cause_code'] as String?;
    final hasAlert = data['alert_id'] != null;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: color,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.card, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (place.isNotEmpty)
                  Text(place, style: AppTextStyles.mono.copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
                if (cause != null) ...[
                  const SizedBox(height: 6),
                  Text(cause, style: AppTextStyles.mono.copyWith(fontWeight: FontWeight.w700, color: color)),
                ],
                if (body != null) ...[
                  const SizedBox(height: 6),
                  Text(body, style: const TextStyle(fontSize: 14, color: AppColors.textMain)),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.card, 0, AppSpacing.card, AppSpacing.card),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(hasAlert ? 'Dismiss' : 'OK'),
                  ),
                ),
                if (hasAlert) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: GradientButton(
                      label: 'View alert',
                      onPressed: () {
                        Navigator.of(context).pop();
                        onView();
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
