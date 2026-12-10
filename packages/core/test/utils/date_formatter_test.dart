import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('DateFormatter', () {
    final date = DateTime(2026, 11, 27, 9, 15);

    test('formats date, time, and date-time', () {
      expect(DateFormatter.formatDate(date), '27 Nov 2026');
      expect(DateFormatter.formatTime(date), '09.15 WIB');
      expect(DateFormatter.formatDateTime(date), '27 Nov 2026 - 09.15 WIB');
    });

    test('formats month and year variants', () {
      expect(DateFormatter.formatMonthYear(date), 'November 2026');
      expect(DateFormatter.formatMonthYearShort(date), 'Nov 2026');
    });

    test('formats a day header with the Indonesian weekday', () {
      expect(DateFormatter.formatDayHeader(date), 'Jumat, 27 Nov 2026');
    });

    test('formats ISO dates with zero padding', () {
      expect(DateFormatter.formatIsoDate(DateTime(2026, 1, 5)), '2026-01-05');
    });
  });
}
