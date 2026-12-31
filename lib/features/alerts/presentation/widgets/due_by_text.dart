import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formats.dart';

/// "Feedback due by" date and time, red with "Overdue" once it has passed;
/// "---" when there is no time limit (Annex D §6).
class DueByText extends StatelessWidget {
  final DateTime? at;
  final double fontSize;
  const DueByText(this.at, {super.key, this.fontSize = 14});

  @override
  Widget build(BuildContext context) {
    final due = at;
    final overdue = due != null && due.isBefore(DateTime.now());
    return Text(
      due == null
          ? '---'
          : '${DateFormats.dateTime(due)}${overdue ? ' · Overdue' : ''}',
      style: AppTextStyles.mono.copyWith(
        fontSize: fontSize,
        color: overdue ? AppColors.failure : null,
        fontWeight: overdue ? FontWeight.w700 : null,
      ),
    );
  }
}
