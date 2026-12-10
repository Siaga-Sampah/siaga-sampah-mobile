import 'enums.dart';

/// Cash deposit handed over from a Leader (giver) to a Collector (recipient).
final class CashHandover {
  const CashHandover({
    required this.id,
    required this.areaId,
    required this.giverId,
    required this.recipientId,
    required this.amount,
    required this.proofPhotoKey,
    required this.status,
    required this.submittedAt,
    this.confirmedAt,
  });

  final String id;
  final String areaId;

  /// `users.id` of the Leader giving the cash.
  final String giverId;

  /// `users.id` of the Collector receiving the cash.
  final String recipientId;

  final int amount;

  /// Object-storage filename of the live-camera proof photo.
  final String proofPhotoKey;

  final HandoverStatus status;
  final DateTime submittedAt;
  final DateTime? confirmedAt;

  CashHandover copyWith({
    String? id,
    String? areaId,
    String? giverId,
    String? recipientId,
    int? amount,
    String? proofPhotoKey,
    HandoverStatus? status,
    DateTime? submittedAt,
    DateTime? confirmedAt,
  }) {
    return CashHandover(
      id: id ?? this.id,
      areaId: areaId ?? this.areaId,
      giverId: giverId ?? this.giverId,
      recipientId: recipientId ?? this.recipientId,
      amount: amount ?? this.amount,
      proofPhotoKey: proofPhotoKey ?? this.proofPhotoKey,
      status: status ?? this.status,
      submittedAt: submittedAt ?? this.submittedAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CashHandover &&
      other.id == id &&
      other.areaId == areaId &&
      other.giverId == giverId &&
      other.recipientId == recipientId &&
      other.amount == amount &&
      other.proofPhotoKey == proofPhotoKey &&
      other.status == status &&
      other.submittedAt == submittedAt &&
      other.confirmedAt == confirmedAt;

  @override
  int get hashCode => Object.hash(
    id,
    areaId,
    giverId,
    recipientId,
    amount,
    proofPhotoKey,
    status,
    submittedAt,
    confirmedAt,
  );

  @override
  String toString() =>
      'CashHandover($id, amount: $amount, status: ${status.wireValue})';
}
