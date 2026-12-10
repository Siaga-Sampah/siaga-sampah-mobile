import 'package:core/core.dart';

import '../models/dues_payment.dart';
import '../models/payment_receipt.dart';

/// Builds a receipt from a settled dues payment.
abstract final class ReceiptBuilder {
  static PaymentReceipt fromPayment(
    DuesPayment payment, {
    required String userName,
  }) {
    final settledAt = payment.confirmedAt ?? payment.paidAt;
    if (settledAt == null) {
      throw const ValidationException('Pembayaran belum lunas.');
    }
    return PaymentReceipt(
      transactionId: payment.token ?? payment.id,
      userName: userName,
      periodLabel: payment.period.label,
      amount: payment.amount,
      method: payment.method,
      paidAt: settledAt,
    );
  }
}
