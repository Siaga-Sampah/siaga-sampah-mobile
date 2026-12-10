/// Masks Indonesian national identity numbers before they reach the UI.
abstract final class NikFormatter {
  /// Returns `'-'` for empty input, otherwise a masked NIK such as
  /// `3275…0012`.
  static String mask(
    String? nik, {
    int visiblePrefix = 4,
    int visibleSuffix = 4,
    String maskCharacter = '…',
  }) {
    final value = nik?.trim() ?? '';
    if (value.isEmpty) return '-';
    if (value.length <= visiblePrefix + visibleSuffix) return value;
    final prefix = value.substring(0, visiblePrefix);
    final suffix = value.substring(value.length - visibleSuffix);
    return '$prefix$maskCharacter$suffix';
  }
}
