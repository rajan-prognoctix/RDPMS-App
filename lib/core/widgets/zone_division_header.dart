import 'package:flutter/material.dart';

import '../auth/jurisdiction.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// "Zone XYZ / Division ABC" header shown above the table on the Annex G
/// mobile pages (Maintenance mode p.211, RDPMS Health Live p.213, Equipment
/// Room Live p.214, Performance p.215). Shows the codes of the user's
/// jurisdiction; a level that is open shows "All".
class ZoneDivisionHeader extends StatelessWidget {
  final Jurisdiction jurisdiction;

  const ZoneDivisionHeader({super.key, required this.jurisdiction});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.neutralSoft,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(child: _Level(label: 'Zone', code: jurisdiction.zc)),
          Expanded(child: _Level(label: 'Division', code: jurisdiction.dc)),
        ],
      ),
    );
  }
}

class _Level extends StatelessWidget {
  final String label;
  final String? code;

  const _Level({required this.label, required this.code});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$label  ', style: AppTextStyles.caption.copyWith(fontSize: 13)),
          TextSpan(
            text: code ?? 'All',
            style: AppTextStyles.mono.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}
