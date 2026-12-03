class Validators {
  Validators._();

  static String? required(String? value, [String field = 'This field']) =>
      (value == null || value.trim().isEmpty) ? '$field is required' : null;

  /// 10-digit Indian mobile number.
  static String? mobile(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Mobile number is required';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(v)) return 'Enter a valid 10-digit mobile number';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) return 'Enter a valid email';
    return null;
  }

  /// Letters, digits and . _ - only; 3–30 characters.
  static String? userId(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'User ID is required';
    if (!RegExp(r'^[A-Za-z0-9._-]{3,30}$').hasMatch(v)) {
      return 'Use 3–30 letters, digits, dot, dash or underscore';
    }
    return null;
  }

  /// Sign-in only: the password must be entered. Strength is not checked
  /// here, so a user whose older password is weaker can still sign in.
  static String? loginPassword(String? value) =>
      (value == null || value.isEmpty) ? 'Password is required' : null;

  /// Strong password, used wherever a password is set (reset, change).
  /// Every rule in [PasswordRule.all] must pass.
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    for (final rule in PasswordRule.all) {
      if (!rule.test(value)) return rule.error;
    }
    return null;
  }
}

/// One strong-password rule, shown as a checklist under new-password fields
/// (`PasswordRulesChecklist`) and checked by [Validators.password].
class PasswordRule {
  /// Checklist text.
  final String label;

  /// Validator message when the rule fails.
  final String error;
  final bool Function(String value) test;

  const PasswordRule(this.label, this.error, this.test);

  static const minLength = 8;
  static const maxLength = 64;

  static final all = <PasswordRule>[
    PasswordRule(
      '$minLength–$maxLength characters',
      'Password must be $minLength–$maxLength characters',
      (v) => v.length >= minLength && v.length <= maxLength,
    ),
    PasswordRule(
      'An uppercase letter (A–Z)',
      'Add an uppercase letter (A–Z)',
      (v) => RegExp('[A-Z]').hasMatch(v),
    ),
    PasswordRule(
      'A lowercase letter (a–z)',
      'Add a lowercase letter (a–z)',
      (v) => RegExp('[a-z]').hasMatch(v),
    ),
    PasswordRule('A number (0–9)', 'Add a number (0–9)', (v) => RegExp(r'\d').hasMatch(v)),
    PasswordRule(
      'A special character (e.g. @ # \$ %)',
      'Add a special character (e.g. @ # \$ %)',
      (v) => RegExp(r'[^A-Za-z0-9\s]').hasMatch(v),
    ),
    PasswordRule(
      'No spaces',
      'Password must not contain spaces',
      (v) => v.isNotEmpty && !RegExp(r'\s').hasMatch(v),
    ),
  ];
}
