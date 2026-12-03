import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../domain/entities/config_setting.dart';

/// Long names for the value columns of a [ConfigSetting].
const _keyNames = {
  'PM': 'Point machine',
  'LC': 'LC gate',
  'TC/AC': 'Track circuit / Axle counter',
};

String _keyName(String key) => _keyNames[key] ?? key;

/// Spacing scale of this tab, so gaps stay consistent (outer and card padding
/// come from [AppSpacing]).
class _Gap {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

/// Soft card shadow in the theme's navy.
final _softShadow = [
  BoxShadow(
    color: AppColors.navy.withValues(alpha: 0.06),
    blurRadius: 18,
    offset: const Offset(0, 6),
  ),
];

/// White surface with a subtle border, radius 14 and a soft shadow.
BoxDecoration _surface({Color color = Colors.white, Color? border}) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: border ?? AppColors.border),
      boxShadow: _softShadow,
    );

/// Configuration tab (Annex D §17; web design W22): every configurable
/// parameter with its values. Editable when [canEdit]; each save is logged.
class ConfigTab extends StatelessWidget {
  final List<ConfigSetting> settings;
  final bool canEdit;
  /// Sends the edited setting; the page shows the result (saved or error).
  final ValueChanged<ConfigSetting> onSave;

  const ConfigTab({
    super.key,
    required this.settings,
    required this.canEdit,
    required this.onSave,
  });

  Future<void> _edit(BuildContext context, ConfigSetting setting) async {
    final updated = await showModalBottomSheet<ConfigSetting>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => _ConfigEditor(setting: setting),
    );
    if (updated == null || !context.mounted) return;
    onSave(updated);
  }

  @override
  Widget build(BuildContext context) {
    if (settings.isEmpty) {
      return const EmptyState('No parameters', icon: Icons.tune);
    }

    // Group by the §17 scope, keeping the table order inside each group.
    final groups = <String, List<ConfigSetting>>{};
    for (final s in settings) {
      groups.putIfAbsent(s.scope, () => []).add(s);
    }
    final notSet = settings
        .where((s) => s.keys.any((k) => !s.valueOf(k).isSet))
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.screen,
        AppSpacing.screen,
        _Gap.xl,
      ),
      children: [
        _Overview(total: settings.length, notSet: notSet, canEdit: canEdit),
        for (final g in groups.entries) ...[
          _GroupTitle(title: g.key, count: g.value.length),
          for (final s in g.value)
            Padding(
              padding: const EdgeInsets.only(bottom: _Gap.lg),
              child: _ParameterCard(
                setting: s,
                onTap: canEdit ? () => _edit(context, s) : null,
              ),
            ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Overview
// ---------------------------------------------------------------------------

/// Summary at the top: what this tab is, and how many parameters still wait
/// for a Zonal Railway value.
class _Overview extends StatelessWidget {
  final int total;
  final int notSet;
  final bool canEdit;

  const _Overview({
    required this.total,
    required this.notSet,
    required this.canEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: _surface(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.tune, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: _Gap.md),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'System parameters',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    SizedBox(height: _Gap.xs),
                    Text(
                      'Annex D §17 · set by the Zonal Railway',
                      style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: _Gap.lg),
          // Three numbers side by side, split by thin dividers.
          Container(
            padding: const EdgeInsets.symmetric(vertical: _Gap.md),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _Stat(label: 'Parameters', value: total, color: AppColors.primary),
                  const VerticalDivider(width: 1, color: AppColors.border),
                  _Stat(label: 'Set', value: total - notSet, color: AppColors.healthy),
                  const VerticalDivider(width: 1, color: AppColors.border),
                  _Stat(label: 'Not set', value: notSet, color: AppColors.predictiveText),
                ],
              ),
            ),
          ),
          const SizedBox(height: _Gap.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Icons.info_outline, size: 16, color: AppColors.textMuted),
              ),
              const SizedBox(width: _Gap.sm),
              Expanded(
                child: Text(
                  canEdit
                      ? 'Tap a parameter to change it. "No time limit" is allowed. '
                          'Every change is written to the audit log.'
                      : 'View only. Users with Admin access can change these parameters.',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(
              '$value',
              style: AppTextStyles.mono.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: _Gap.xs),
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ],
        ),
      );
}

// ---------------------------------------------------------------------------
// Groups and parameter cards
// ---------------------------------------------------------------------------

/// Section heading with an accent bar and a count badge.
class _GroupTitle extends StatelessWidget {
  final String title;
  final int count;

  const _GroupTitle({required this.title, required this.count});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(_Gap.xs, _Gap.xl + _Gap.sm, _Gap.xs, _Gap.md),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: _Gap.sm + 2),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMain,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.neutralSoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: AppTextStyles.mono.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textLabel,
                ),
              ),
            ),
          ],
        ),
      );
}

/// Small grey tag with an icon (source clause, unit).
class _MetaTag extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaTag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textMuted),
          const SizedBox(width: _Gap.xs),
          Text(text, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ],
      );
}

/// Number badge: rounded square in light blue.
class _NumberBadge extends StatelessWidget {
  final int number;
  final double size;

  const _NumberBadge(this.number, {this.size = 34});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '$number',
          style: AppTextStyles.mono.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      );
}

/// One §17 parameter: number, title, source and unit, then its values as a
/// light two-column grid.
class _ParameterCard extends StatelessWidget {
  final ConfigSetting setting;
  final VoidCallback? onTap;

  const _ParameterCard({required this.setting, this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = setting;
    final radius = BorderRadius.circular(14);
    return DecoratedBox(
      decoration: _surface(),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _NumberBadge(s.number),
                    const SizedBox(width: _Gap.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.title,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMain,
                            ),
                          ),
                          const SizedBox(height: _Gap.sm),
                          Wrap(
                            spacing: _Gap.md,
                            runSpacing: _Gap.xs,
                            children: [
                              _MetaTag(icon: Icons.menu_book_outlined, text: s.source),
                              _MetaTag(icon: Icons.straighten, text: s.unit),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (onTap != null) ...[
                      const SizedBox(width: _Gap.sm),
                      const Icon(Icons.chevron_right, color: AppColors.textMuted),
                    ],
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: _Gap.lg),
                  child: Divider(height: 1, color: AppColors.border),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = _Gap.md;
                    final single = s.keys.length == 1;
                    final width = single
                        ? constraints.maxWidth
                        : (constraints.maxWidth - gap) / 2;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final k in s.keys)
                          SizedBox(
                            width: width,
                            child: _ValueTile(
                              label: single ? 'Value' : _keyName(k),
                              value: s.valueOf(k),
                              unit: s.unit,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Colours of a value: light grey when set, green for "No time limit",
/// amber when the Zonal Railway hasn't set it yet.
(Color bg, Color border, Color fg) _valueColors(ConfigValue v) => v.noTimeLimit
    ? (AppColors.healthySoft, AppColors.healthy.withValues(alpha: 0.25), AppColors.healthy)
    : v.isSet
        ? (AppColors.surfaceMuted, AppColors.border, AppColors.textMain)
        : (AppColors.predictiveSoft, AppColors.predictive.withValues(alpha: 0.3), AppColors.predictiveText);

class _ValueTile extends StatelessWidget {
  final String label;
  final ConfigValue value;
  final String unit;

  const _ValueTile({required this.label, required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = _valueColors(value);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: _Gap.md, vertical: _Gap.md - 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: _Gap.xs),
          Text(
            value.display(unit),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.mono.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Edit sheet
// ---------------------------------------------------------------------------

/// Bottom-sheet editor: one number per column, or "No time limit". Empty and
/// unchecked = "Not set". Pops the updated setting, or null on cancel.
class _ConfigEditor extends StatefulWidget {
  final ConfigSetting setting;
  const _ConfigEditor({required this.setting});

  @override
  State<_ConfigEditor> createState() => _ConfigEditorState();
}

class _ConfigEditorState extends State<_ConfigEditor> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers;
  late final Map<String, bool> _noLimit;

  @override
  void initState() {
    super.initState();
    final s = widget.setting;
    _controllers = {
      for (final k in s.keys)
        k: TextEditingController(text: _format(s.valueOf(k).amount)),
    };
    _noLimit = {for (final k in s.keys) k: s.valueOf(k).noTimeLimit};
  }

  static String _format(double? a) {
    if (a == null) return '';
    return a == a.roundToDouble() ? a.toInt().toString() : a.toString();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final s = widget.setting;
    final values = <String, ConfigValue>{
      for (final k in s.keys)
        k: _noLimit[k]!
            ? const ConfigValue.noTimeLimit()
            : (_controllers[k]!.text.trim().isEmpty
                  ? const ConfigValue.notSet()
                  : ConfigValue(double.parse(_controllers[k]!.text.trim()))),
    };
    Navigator.pop(context, s.copyWith(values: values));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.setting;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            0,
            AppSpacing.screen,
            AppSpacing.screen,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header: same badge and title as the parameter card.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _NumberBadge(s.number, size: 32),
                    const SizedBox(width: _Gap.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.title,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.3,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: _Gap.xs),
                          Wrap(
                            spacing: _Gap.md,
                            runSpacing: _Gap.xs,
                            children: [
                              _MetaTag(icon: Icons.category_outlined, text: s.scope),
                              _MetaTag(icon: Icons.menu_book_outlined, text: s.source),
                              _MetaTag(icon: Icons.straighten, text: s.unit),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: _Gap.md),
                  child: Divider(height: 1, color: AppColors.border),
                ),
                for (final k in s.keys)
                  Padding(
                    padding: const EdgeInsets.only(bottom: _Gap.sm),
                    child: _EditTile(
                      label: s.keys.length == 1 ? 'Value' : _keyName(k),
                      unit: s.unit,
                      controller: _controllers[k]!,
                      noLimit: _noLimit[k]!,
                      onNoLimitChanged: (v) => setState(() => _noLimit[k] = v),
                    ),
                  ),
                const Row(
                  children: [
                    Icon(Icons.info_outline, size: 14, color: AppColors.textMuted),
                    SizedBox(width: _Gap.xs + 2),
                    Expanded(
                      child: Text(
                        'Leave a value empty for "Not set".',
                        style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: _Gap.lg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: _Gap.md),
                    Expanded(
                      flex: 2,
                      // Same height as Cancel (compact sheet).
                      child: SizedBox(
                        height: 46,
                        child: GradientButton(
                          label: 'Save',
                          leadingIcon: Icons.check,
                          onPressed: _save,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One value in the edit sheet: label and "No time limit" switch on top,
/// number field below. Turns light green while "No time limit" is on.
class _EditTile extends StatelessWidget {
  final String label;
  final String unit;
  final TextEditingController controller;
  final bool noLimit;
  final ValueChanged<bool> onNoLimitChanged;

  const _EditTile({
    required this.label,
    required this.unit,
    required this.controller,
    required this.noLimit,
    required this.onNoLimitChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.fromLTRB(_Gap.md, 2, 0, _Gap.md - 2),
      decoration: BoxDecoration(
        color: noLimit ? AppColors.healthySoft : AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: noLimit ? AppColors.healthy.withValues(alpha: 0.3) : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMain,
                  ),
                ),
              ),
              Text(
                'No time limit',
                style: TextStyle(
                  fontSize: 12,
                  color: noLimit ? AppColors.healthy : AppColors.textMuted,
                  fontWeight: noLimit ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              Transform.scale(
                scale: 0.7,
                child: Switch(
                  value: noLimit,
                  activeTrackColor: AppColors.healthy,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: onNoLimitChanged,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: _Gap.md),
            child: TextFormField(
              controller: controller,
              enabled: !noLimit,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              style: AppTextStyles.mono.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                filled: true,
                fillColor: Colors.white,
                hintText: noLimit ? 'No time limit' : 'Not set',
                suffixText: unit,
              ),
              validator: (v) {
                if (noLimit || v == null || v.trim().isEmpty) return null;
                final n = double.tryParse(v.trim());
                return n == null || n <= 0 ? 'Enter a number above 0' : null;
              },
            ),
          ),
        ],
      ),
    );
  }
}
