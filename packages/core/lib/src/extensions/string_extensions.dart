/// Small, UI-agnostic string helpers.
extension StringExtensions on String {
  /// Whether the value is empty or only whitespace.
  bool get isBlank => trim().isEmpty;

  /// Inverse of [isBlank].
  bool get isNotBlank => !isBlank;

  /// Returns `null` when the value is blank, otherwise the original value.
  String? get nullIfBlank => isBlank ? null : this;

  /// Returns `'-'` when the value is blank, otherwise the original value.
  String get orDash => isBlank ? '-' : this;

  /// Uppercases the first character and keeps the rest unchanged.
  String get capitalized {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}
