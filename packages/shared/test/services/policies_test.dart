import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('PickupPolicy', () {
    final today = DateTime(2026, 11, 27);

    test('accepts a valid H-1 date and available quota', () {
      expect(
        () => PickupPolicy.validateSubmission(
          pickupDate: DateTime(2026, 11, 28),
          today: today,
          existingCount: 0,
        ),
        returnsNormally,
      );
    });

    test('rejects today and past dates', () {
      expect(
        () => PickupPolicy.validateSubmission(
          pickupDate: today,
          today: today,
          existingCount: 0,
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects a full daily quota', () {
      expect(
        () => PickupPolicy.validateSubmission(
          pickupDate: DateTime(2026, 11, 28),
          today: today,
          existingCount: PickupPolicy.maxRequestsPerDay,
        ),
        throwsA(
          isA<QuotaExceededException>()
              .having((error) => error.limit, 'limit', 5)
              .having((error) => error.used, 'used', 5),
        ),
      );
    });
  });

  group('ReceiptBuilder', () {
    final paid = DuesPayment(
      id: 'payment-1',
      areaId: 'area-1',
      userId: 'resident-1',
      userName: 'Budi Santoso',
      period: const MonthYear(year: 2026, month: 11),
      amount: 25000,
      method: PaymentMethod.cash,
      status: PaymentStatus.paid,
      token: 'TUN-2611-001',
      paidAt: DateTime(2026, 11, 27, 9),
      confirmedAt: DateTime(2026, 11, 27, 10),
    );

    test('builds a receipt from a settled payment', () {
      final receipt = ReceiptBuilder.fromPayment(
        paid,
        userName: 'Budi Santoso',
      );

      expect(receipt.transactionId, 'TUN-2611-001');
      expect(receipt.userName, 'Budi Santoso');
      expect(receipt.periodLabel, 'November 2026');
      expect(receipt.amount, 25000);
      expect(receipt.method, PaymentMethod.cash);
      expect(receipt.paidAt, DateTime(2026, 11, 27, 10));
    });

    test('rejects an unsettled payment', () {
      final pending = DuesPayment(
        id: paid.id,
        areaId: paid.areaId,
        userId: paid.userId,
        userName: paid.userName,
        period: paid.period,
        amount: paid.amount,
        method: paid.method,
        status: PaymentStatus.pending,
        token: paid.token,
      );

      expect(
        () => ReceiptBuilder.fromPayment(pending, userName: 'Budi'),
        throwsA(isA<ValidationException>()),
      );
    });
  });
}
