import 'package:core/core.dart';

import '../models/dues_payment.dart';
import '../models/enums.dart';

/// Monthly sanitation dues and cash confirmation workflow.
abstract interface class DuesRepository {
  Future<List<DuesPayment>> getByArea(
    String areaId, {
    MonthYear? period,
    PaymentStatus? status,
  });

  Future<List<DuesPayment>> getForResident(String userId);

  Future<List<DuesPayment>> getPending(String areaId);

  /// Resolves a cash token (`TUN-YYMM-NNN`) shown by the Resident.
  Future<DuesPayment?> getByToken(String token);

  /// Creates or updates the resident's payment for [period] and moves it to
  /// `pending` with a unique cash token.
  Future<DuesPayment> submitCashPayment({
    required String userId,
    required MonthYear period,
    required int amount,
  });

  Future<DuesPayment> confirmCashPayment(String paymentId);

  Future<DuesPayment> rejectCashPayment(String paymentId, {String? reason});
}
