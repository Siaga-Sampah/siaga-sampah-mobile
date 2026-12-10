import 'enums.dart';

/// Downloadable proof of a settled dues payment.
final class PaymentReceipt {
  const PaymentReceipt({
    required this.transactionId,
    required this.userName,
    required this.periodLabel,
    required this.amount,
    required this.method,
    required this.paidAt,
  });

  final String transactionId;
  final String userName;
  final String periodLabel;
  final int amount;
  final PaymentMethod method;
  final DateTime paidAt;

  @override
  bool operator ==(Object other) =>
      other is PaymentReceipt &&
      other.transactionId == transactionId &&
      other.userName == userName &&
      other.periodLabel == periodLabel &&
      other.amount == amount &&
      other.method == method &&
      other.paidAt == paidAt;

  @override
  int get hashCode => Object.hash(
    transactionId,
    userName,
    periodLabel,
    amount,
    method,
    paidAt,
  );

  @override
  String toString() => 'PaymentReceipt($transactionId, $amount)';
}
