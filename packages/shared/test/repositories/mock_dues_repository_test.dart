import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../test_helpers.dart';

void main() {
  late MockDataSource data;
  late MockDuesRepository dues;

  setUp(() {
    data = createDataSource();
    dues = MockDuesRepository(data, zeroConfig);
  });

  group('MockDuesRepository', () {
    final period = MonthYear.fromDate(testNow);

    test('filters dues by period and status', () async {
      final area = data.areas[2];

      final current = await dues.getByArea(area.id, period: period);
      expect(current, hasLength(5));

      final paid = await dues.getByArea(
        area.id,
        period: period,
        status: PaymentStatus.paid,
      );
      expect(paid, hasLength(2));
    });

    test('returns resident history sorted by period', () async {
      final resident = data.residentsIn(data.areas[2].id).first;

      final history = await dues.getForResident(resident.id);
      expect(history, hasLength(2));
      expect(history.first.period, period);
    });

    test('finds pending confirmations and token lookups', () async {
      final area = data.areas[2];

      final pending = await dues.getPendingConfirmations(area.id);
      expect(pending, hasLength(1));
      expect(pending.first.status, PaymentStatus.pendingConfirmation);

      final byToken = await dues.getByToken(pending.first.token!);
      expect(byToken, pending.first);
      expect(await dues.getByToken('UNKNOWN'), isNull);
    });

    test('submits and confirms a cash payment', () async {
      final resident = data.residentsIn(data.areas[2].id)[2];

      final submitted = await dues.submitCashPayment(
        residentId: resident.id,
        period: period,
        amount: 25000,
      );
      expect(submitted.status, PaymentStatus.pendingConfirmation);
      expect(submitted.token, isNotNull);
      expect(submitted.token, startsWith('TUN-'));

      final confirmed = await dues.confirmCashPayment(submitted.id);
      expect(confirmed.status, PaymentStatus.paid);
      expect(confirmed.confirmedAt, isNotNull);
    });

    test('rejects a pending payment and blocks invalid transitions', () async {
      final area = data.areas[2];
      final pending = (await dues.getPendingConfirmations(area.id)).first;

      final rejected = await dues.rejectCashPayment(
        pending.id,
        reason: 'Nominal kurang',
      );
      expect(rejected.status, PaymentStatus.rejected);
      expect(rejected.rejectionReason, 'Nominal kurang');

      expect(
        () => dues.confirmCashPayment(pending.id),
        throwsA(isA<ConflictException>()),
      );
    });

    test('cannot submit for an already paid period', () async {
      final paid = data.duesPayments.firstWhere(
        (payment) =>
            payment.period == period && payment.status == PaymentStatus.paid,
      );

      expect(
        () => dues.submitCashPayment(
          residentId: paid.residentId,
          period: period,
          amount: 25000,
        ),
        throwsA(isA<ConflictException>()),
      );
    });

    test('validates the amount and resident', () async {
      final resident = data.residentsIn(data.areas[2].id).first;

      expect(
        () => dues.submitCashPayment(
          residentId: resident.id,
          period: period,
          amount: 0,
        ),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => dues.submitCashPayment(
          residentId: 'missing',
          period: period,
          amount: 25000,
        ),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
