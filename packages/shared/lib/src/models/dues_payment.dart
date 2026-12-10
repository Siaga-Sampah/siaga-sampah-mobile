import 'package:core/core.dart';

import 'enums.dart';

/// A monthly sanitation dues payment for one resident.
final class DuesPayment {
  const DuesPayment({
    required this.id,
    required this.areaId,
    required this.residentId,
    required this.residentName,
    required this.period,
    required this.amount,
    required this.method,
    required this.status,
    this.token,
    this.paidAt,
    this.confirmedAt,
    this.rejectionReason,
  });

  final String id;
  final String areaId;
  final String residentId;
  final String residentName;
  final MonthYear period;
  final int amount;
  final PaymentMethod method;
  final PaymentStatus status;

  /// Unique cash token shown to the resident and checked by the Leader.
  final String? token;

  final DateTime? paidAt;
  final DateTime? confirmedAt;
  final String? rejectionReason;

  DuesPayment copyWith({
    String? id,
    String? areaId,
    String? residentId,
    String? residentName,
    MonthYear? period,
    int? amount,
    PaymentMethod? method,
    PaymentStatus? status,
    String? token,
    DateTime? paidAt,
    DateTime? confirmedAt,
    String? rejectionReason,
  }) {
    return DuesPayment(
      id: id ?? this.id,
      areaId: areaId ?? this.areaId,
      residentId: residentId ?? this.residentId,
      residentName: residentName ?? this.residentName,
      period: period ?? this.period,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      status: status ?? this.status,
      token: token ?? this.token,
      paidAt: paidAt ?? this.paidAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DuesPayment &&
      other.id == id &&
      other.areaId == areaId &&
      other.residentId == residentId &&
      other.residentName == residentName &&
      other.period == period &&
      other.amount == amount &&
      other.method == method &&
      other.status == status &&
      other.token == token &&
      other.paidAt == paidAt &&
      other.confirmedAt == confirmedAt &&
      other.rejectionReason == rejectionReason;

  @override
  int get hashCode => Object.hash(
    id,
    areaId,
    residentId,
    residentName,
    period,
    amount,
    method,
    status,
    token,
    paidAt,
    confirmedAt,
    rejectionReason,
  );

  @override
  String toString() =>
      'DuesPayment($residentName, ${period.label}, ${status.wireValue})';
}
