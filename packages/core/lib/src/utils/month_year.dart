import 'date_formatter.dart';

/// Immutable month/year period used by filters, dues, and analytics.
final class MonthYear implements Comparable<MonthYear> {
  const MonthYear({required this.year, required this.month})
    : assert(month >= 1 && month <= 12, 'month must be between 1 and 12');

  factory MonthYear.fromDate(DateTime date) =>
      MonthYear(year: date.year, month: date.month);

  final int year;
  final int month;

  /// Absolute month index, useful for arithmetic and comparison.
  int get index => year * 12 + (month - 1);

  DateTime get start => DateTime(year, month);

  DateTime get endExclusive => DateTime(year, month + 1);

  bool contains(DateTime date) => date.year == year && date.month == month;

  MonthYear next([int steps = 1]) {
    final target = index + steps;
    return MonthYear(year: target ~/ 12, month: target % 12 + 1);
  }

  MonthYear previous([int steps = 1]) => next(-steps);

  /// `November 2026`.
  String get label => DateFormatter.formatMonthYear(start);

  /// `Nov 2026`.
  String get shortLabel => DateFormatter.formatMonthYearShort(start);

  @override
  int compareTo(MonthYear other) => index.compareTo(other.index);

  @override
  bool operator ==(Object other) =>
      other is MonthYear && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => label;
}
