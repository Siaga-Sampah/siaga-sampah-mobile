import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('Validators', () {
    test('required', () {
      expect(Validators.required(null, fieldName: 'Nama'), isNotNull);
      expect(Validators.required('  ', fieldName: 'Nama'), isNotNull);
      expect(Validators.required('Budi', fieldName: 'Nama'), isNull);
    });

    test('nik requires exactly 16 digits', () {
      expect(Validators.nik('3275011504800012'), isNull);
      expect(Validators.nik('3275 0115 0480 0012'), isNull);
      expect(Validators.nik('327501150480001'), isNotNull);
      expect(Validators.nik('327501150480001a'), isNotNull);
      expect(Validators.nik(null), isNotNull);
    });

    test('phone accepts Indonesian formats', () {
      expect(Validators.phone('081234567890'), isNull);
      expect(Validators.phone('+6281234567890'), isNull);
      expect(Validators.phone('6281234567890'), isNull);
      expect(Validators.phone('071234567890'), isNotNull);
      expect(Validators.phone('12345'), isNotNull);
    });

    test('email', () {
      expect(Validators.email('admin@gmail.com'), isNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });

    test('password enforces the minimum length', () {
      expect(Validators.password('12345678'), isNull);
      expect(Validators.password('1234567'), isNotNull);
      expect(Validators.password(null), isNotNull);
    });

    test('pickupDate enforces H-1', () {
      final today = DateTime(2026, 11, 27);

      expect(Validators.pickupDate(null, today: today), isNotNull);
      expect(Validators.pickupDate(today, today: today), isNotNull);
      expect(
        Validators.pickupDate(DateTime(2026, 11, 26), today: today),
        isNotNull,
      );
      expect(
        Validators.pickupDate(DateTime(2026, 11, 28), today: today),
        isNull,
      );
      expect(
        Validators.pickupDate(DateTime(2026, 12, 1), today: today),
        isNull,
      );
    });

    test('pickupQuota enforces the daily limit', () {
      expect(Validators.pickupQuota(existingCount: 0, maxPerDay: 5), isNull);
      expect(Validators.pickupQuota(existingCount: 4, maxPerDay: 5), isNull);
      expect(Validators.pickupQuota(existingCount: 5, maxPerDay: 5), isNotNull);
      expect(Validators.pickupQuota(existingCount: 0, maxPerDay: 0), isNotNull);
    });

    test('positiveNumber', () {
      expect(Validators.positiveNumber(1), isNull);
      expect(Validators.positiveNumber(0), isNotNull);
      expect(Validators.positiveNumber(null), isNotNull);
    });
  });
}
