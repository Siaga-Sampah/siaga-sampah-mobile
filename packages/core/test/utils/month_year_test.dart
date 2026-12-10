import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('MonthYear', () {
    const november2026 = MonthYear(year: 2026, month: 11);

    test('fromDate and labels', () {
      final period = MonthYear.fromDate(DateTime(2026, 11, 27));

      expect(period, november2026);
      expect(period.label, 'November 2026');
      expect(period.shortLabel, 'Nov 2026');
      expect(period.start, DateTime(2026, 11));
      expect(period.endExclusive, DateTime(2026, 12));
    });

    test('contains checks the calendar month', () {
      expect(november2026.contains(DateTime(2026, 11, 1)), isTrue);
      expect(november2026.contains(DateTime(2026, 12, 1)), isFalse);
    });

    test('next and previous cross year boundaries', () {
      expect(november2026.next(), const MonthYear(year: 2026, month: 12));
      expect(
        const MonthYear(year: 2026, month: 12).next(),
        const MonthYear(year: 2027, month: 1),
      );
      expect(
        const MonthYear(year: 2026, month: 1).previous(),
        const MonthYear(year: 2025, month: 12),
      );
    });

    test('comparison is chronological', () {
      expect(
        november2026.compareTo(const MonthYear(year: 2026, month: 12)),
        lessThan(0),
      );
      expect(
        november2026.compareTo(const MonthYear(year: 2025, month: 12)),
        greaterThan(0),
      );
    });
  });
}
