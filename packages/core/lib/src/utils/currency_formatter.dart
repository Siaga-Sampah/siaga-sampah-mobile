/// Indonesian Rupiah formatting (`Rp25.000`, `Rp 3.250.000`, `Rp650rb`).
abstract final class CurrencyFormatter {
  /// Formats a full Rupiah amount using `.` as the thousands separator.
  ///
  /// ```dart
  /// CurrencyFormatter.rupiah(25000); // Rp25.000
  /// CurrencyFormatter.rupiah(3250000, withSpace: true); // Rp 3.250.000
  /// ```
  static String rupiah(
    num value, {
    bool withSpace = false,
    int fractionDigits = 0,
  }) {
    final negative = value < 0;
    final fixed = value.abs().toStringAsFixed(fractionDigits);
    final parts = fixed.split('.');
    final grouped = _groupThousands(parts.first);
    final decimals = parts.length > 1 && parts[1].isNotEmpty
        ? ',${parts[1]}'
        : '';
    final prefix = '${negative ? '-' : ''}Rp${withSpace ? ' ' : ''}';
    return '$prefix$grouped$decimals';
  }

  /// Compact form used by KPI banners (`Rp650rb`, `Rp4,35jt`).
  static String compact(num value, {bool withSpace = false}) {
    final absolute = value.abs();
    final prefix = '${value < 0 ? '-' : ''}Rp${withSpace ? ' ' : ''}';
    if (absolute >= 1000000) {
      return '$prefix${_compactNumber(absolute / 1000000)}jt';
    }
    if (absolute >= 1000) {
      return '$prefix${_compactNumber(absolute / 1000)}rb';
    }
    return '$prefix${_groupThousands(absolute.toStringAsFixed(0))}';
  }

  static String _compactNumber(double value) {
    final trimmed = value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');
    return trimmed.replaceAll('.', ',');
  }

  static String _groupThousands(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
