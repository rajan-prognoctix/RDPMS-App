import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/validators.dart';

/// Live checklist of the strong-password rules ([PasswordRule.all]) for a
/// new-password field. Each rule turns green once [controller]'s text meets it.
class PasswordRulesChecklist extends StatelessWidget {
  final TextEditingController controller;

  const PasswordRulesChecklist({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final rule in PasswordRule.all)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: _RuleRow(label: rule.label, met: rule.test(value.text)),
            ),
        ],
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  final String label;
  final bool met;

  const _RuleRow({required this.label, required this.met});

  @override
  Widget build(BuildContext context) {
    final color = met ? AppColors.healthy : AppColors.textMuted;
    return Semantics(
      label: '$label: ${met ? 'done' : 'not yet'}',
      excludeSemantics: true,
      child: Row(
        children: [
          Icon(met ? Icons.check_circle : Icons.radio_button_unchecked, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(child: Text(label, style: TextStyle(fontSize: 12, color: color))),
        ],
      ),
    );
  }
}
