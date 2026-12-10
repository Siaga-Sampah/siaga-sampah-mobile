/// Date and time helpers that do not depend on Flutter or domain types.
extension DateTimeExtensions on DateTime {
  /// Midnight of the same calendar day.
  DateTime get dateOnly => DateTime(year, month, day);

  /// Alias for [dateOnly].
  DateTime get startOfDay => dateOnly;

  /// Last representable instant of the same calendar day.
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999, 999);

  /// Whether both values fall on the same calendar day.
  bool isSameDate(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Adds calendar months, clamping the day to the last day of the target
  /// month (e.g. 31 Jan + 1 month = 28/29 Feb).
  DateTime addMonths(int months) {
    final totalMonths = year * 12 + (month - 1) + months;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = totalMonths % 12 + 1;
    final lastDay = DateTime(targetYear, targetMonth + 1, 0).day;
    return DateTime(
      targetYear,
      targetMonth,
      day > lastDay ? lastDay : day,
      hour,
      minute,
      second,
      millisecond,
      microsecond,
    );
  }
}
