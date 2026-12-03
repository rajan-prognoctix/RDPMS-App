import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Shared text styles (see CLAUDE.md → UI design).
class AppTextStyles {
  AppTextStyles._();

  /// Font size for form field labels and hints across the whole app.
  static const double fieldTextSize = 14;

  /// Label shown above a form field (Login, Forgot password).
  static const TextStyle fieldLabel = TextStyle(
    fontSize: fieldTextSize,
    fontWeight: FontWeight.w600,
    color: AppColors.textLabel,
  );

  /// Label inside a Material text field / dropdown (`InputDecoration.labelText`).
  static const TextStyle inputLabel = TextStyle(
    fontSize: fieldTextSize,
    color: AppColors.textMuted,
  );

  /// Placeholder text (`InputDecoration.hintText`).
  static const TextStyle fieldHint = TextStyle(
    fontSize: fieldTextSize,
    color: AppColors.textMuted,
  );

  /// Numbers and codes (asset numbers, cause codes, times, readings).
  /// IBM Plex Mono isn't bundled yet, so the platform monospace font is used.
  static const String monoFamily = 'monospace';
  static const TextStyle mono = TextStyle(
    fontFamily: monoFamily,
    fontWeight: FontWeight.w500,
    color: AppColors.textMain,
  );

  /// Label / value of a key–value row in a details card (M07 Alert details).
  static const TextStyle kvLabel = TextStyle(
    fontSize: 14,
    color: AppColors.textMuted,
  );
  static const TextStyle kvValue = TextStyle(
    fontSize: 14,
    color: AppColors.textMain,
  );

  /// Card heading inside a details screen ("Alert trail", …).
  static const TextStyle cardTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textMain,
  );

  /// Small muted caption (tile labels, timeline sub-lines).
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: AppColors.textMuted,
  );
}
