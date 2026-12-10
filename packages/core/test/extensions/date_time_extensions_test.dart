import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('DateTimeExtensions', () {
    test('dateOnly and endOfDay', () {
      final date = DateTime(2026, 11, 27, 9, 15, 30);

      expect(date.dateOnly, DateTime(2026, 11, 27));
      expect(date.startOfDay, DateTime(2026, 11, 27));
      expect(date.endOfDay, DateTime(2026, 11, 27, 23, 59, 59, 999, 999));
    });

    test('isSameDate ignores time', () {
      final morning = DateTime(2026, 11, 27, 8);
      final evening = DateTime(2026, 11, 27, 20);

      expect(morning.isSameDate(evening), isTrue);
      expect(morning.isSameDate(evening.add(const Duration(days: 1))), isFalse);
    });

    test('addMonths clamps the day to the target month', () {
      final january31 = DateTime(2026, 1, 31, 10, 30);

      expect(january31.addMonths(1), DateTime(2026, 2, 28, 10, 30));
      expect(DateTime(2024, 1, 31).addMonths(1), DateTime(2024, 2, 29));
    });

    test('addMonths supports negative offsets', () {
      expect(DateTime(2026, 3, 31).addMonths(-1), DateTime(2026, 2, 28));
      expect(DateTime(2026, 1, 15).addMonths(-1), DateTime(2025, 12, 15));
    });
  });
}
