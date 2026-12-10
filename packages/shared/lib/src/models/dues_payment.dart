import 'package:core/core.dart';

import 'enums.dart';

/// A monthly sanitation dues payment for one resident.
final class DuesPayment {
  const DuesPayment({
    required this.id,
    required this.areaId,
    required this.userId,
    required this.userName,
    required this.period,
    required this.amount,
    required this.method,
    required this.status,
    this.token,
    this.paidAt,
    this.confirmedBy,
    this.confirmedAt,
    this.rejectionReason,
  });

  final String id;
  final String areaId;
  final String userId;
  final String userName;
  final MonthYear period;
  final int amount;
  final PaymentMethod method;
  final PaymentStatus status;

  /// Unique cash reference (`TUN-YYMM-NNN`) shown as a QR by the Resident.
  final String? token;

  /// When the Resident claimed payment; set on submit.
  final DateTime? paidAt;

  /// Leader account id that confirmed or rejected the payment.
  final String? confirmedBy;
  final DateTime? confirmedAt;
  final String? rejectionReason;

  DuesPayment copyWith({
    String? id,
    String? areaId,
    String? userId,
    String? userName,
    MonthYear? period,
    int? amount,
    PaymentMethod? method,
    PaymentStatus? status,
    String? token,
    DateTime? paidAt,
    String? confirmedBy,
    DateTime? confirmedAt,
    String? rejectionReason,
  }) {
    return DuesPayment(
      id: id ?? this.id,
      areaId: areaId ?? this.areaId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      period: period ?? this.period,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      status: status ?? this.status,
      token: token ?? this.token,
      paidAt: paidAt ?? this.paidAt,
      confirmedBy: confirmedBy ?? this.confirmedBy,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DuesPayment &&
      other.id == id &&
      other.areaId == areaId &&
      other.userId == userId &&
      other.userName == userName &&
      other.period == period &&
      other.amount == amount &&
      other.method == method &&
      other.status == status &&
      other.token == token &&
      other.paidAt == paidAt &&
      other.confirmedBy == confirmedBy &&
      other.confirmedAt == confirmedAt &&
      other.rejectionReason == rejectionReason;

  @override
  int get hashCode => Object.hash(
    id,
    areaId,
    userId,
    userName,
    period,
    amount,
    method,
    status,
    token,
    paidAt,
    confirmedBy,
    confirmedAt,
    rejectionReason,
  );

  @override
  String toString() =>
      'DuesPayment($userName, ${period.label}, ${status.wireValue})';
}
