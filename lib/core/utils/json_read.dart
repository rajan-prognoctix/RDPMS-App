/// Safe reads of API JSON values. The gateway may send a number where a
/// string is expected (ids), a string or double where an int is expected,
/// or 0/1 / "true" for booleans; one such field must not fail a whole list.
class JsonRead {
  JsonRead._();

  /// Text of [value]; '' when missing.
  static String str(Object? value) => value?.toString() ?? '';

  /// Text of [value]; null when missing or empty.
  static String? strOrNull(Object? value) {
    final text = value?.toString();
    return text == null || text.isEmpty ? null : text;
  }

  /// Whole number of [value] (int, double or numeric text); [fallback] otherwise.
  static int integer(Object? value, {int fallback = 0}) => switch (value) {
        int v => v,
        num v => v.round(),
        String v => num.tryParse(v.trim())?.round() ?? fallback,
        _ => fallback,
      };

  /// Boolean of [value] (bool, 0/1, "true"/"false"); [fallback] otherwise.
  static bool boolean(Object? value, {bool fallback = false}) => switch (value) {
        bool v => v,
        num v => v != 0,
        String v => switch (v.trim().toLowerCase()) {
            'true' || '1' || 'yes' => true,
            'false' || '0' || 'no' => false,
            _ => fallback,
          },
        _ => fallback,
      };
}
