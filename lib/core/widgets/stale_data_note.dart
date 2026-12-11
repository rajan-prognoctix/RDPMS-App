import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/date_formats.dart';

/// Shown above data that could not be refreshed (offline or server error):
/// the page keeps the last data it loaded and says how old it is.
class StaleDataNote extends StatelessWidget {
  /// When the data on screen was loaded.
  final DateTime loadedAt;

  const StaleDataNote({super.key, required this.loadedAt});

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.isSameDay(loadedAt, DateTime.now());
    final when = today
        ? DateFormats.time(loadedAt)
        : '${DateFormats.dateDash(loadedAt)} ${DateFormats.time(loadedAt)}';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.predictiveSoft,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.predictive),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 18,
            color: AppColors.predictiveText,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Could not refresh. Last updated $when',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.predictiveText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
