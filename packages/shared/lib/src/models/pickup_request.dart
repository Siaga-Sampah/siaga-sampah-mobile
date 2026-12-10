import 'enums.dart';

/// An additional/event pickup request submitted by a resident.
///
/// Four statuses only: `submitted` -> `scheduled` | `rejected`, then
/// `scheduled` -> `completed`. There is no pickup time and no `reviewed` state.
final class PickupRequest {
  const PickupRequest({
    required this.id,
    required this.areaId,
    required this.userId,
    required this.userName,
    required this.userAddress,
    required this.eventType,
    required this.pickupDate,
    required this.status,
    required this.createdAt,
    this.notes,
    this.reviewedBy,
    this.reviewedAt,
    this.rejectionReason,
    this.completedBy,
    this.completedAt,
  });

  final String id;
  final String areaId;
  final String userId;
  final String userName;
  final String userAddress;
  final String eventType;
  final DateTime pickupDate;
  final PickupStatus status;
  final DateTime createdAt;
  final String? notes;

  /// Leader account id when the request was approved or rejected.
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? rejectionReason;

  /// Collector account id when a scheduled request was marked completed.
  final String? completedBy;
  final DateTime? completedAt;

  PickupRequest copyWith({
    String? id,
    String? areaId,
    String? userId,
    String? userName,
    String? userAddress,
    String? eventType,
    DateTime? pickupDate,
    PickupStatus? status,
    DateTime? createdAt,
    String? notes,
    String? reviewedBy,
    DateTime? reviewedAt,
    String? rejectionReason,
    String? completedBy,
    DateTime? completedAt,
  }) {
    return PickupRequest(
      id: id ?? this.id,
      areaId: areaId ?? this.areaId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAddress: userAddress ?? this.userAddress,
      eventType: eventType ?? this.eventType,
      pickupDate: pickupDate ?? this.pickupDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      completedBy: completedBy ?? this.completedBy,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PickupRequest &&
      other.id == id &&
      other.areaId == areaId &&
      other.userId == userId &&
      other.userName == userName &&
      other.userAddress == userAddress &&
      other.eventType == eventType &&
      other.pickupDate == pickupDate &&
      other.status == status &&
      other.createdAt == createdAt &&
      other.notes == notes &&
      other.reviewedBy == reviewedBy &&
      other.reviewedAt == reviewedAt &&
      other.rejectionReason == rejectionReason &&
      other.completedBy == completedBy &&
      other.completedAt == completedAt;

  @override
  int get hashCode => Object.hash(
    id,
    areaId,
    userId,
    userName,
    userAddress,
    eventType,
    pickupDate,
    status,
    createdAt,
    notes,
    reviewedBy,
    reviewedAt,
    rejectionReason,
    completedBy,
    completedAt,
  );

  @override
  String toString() => 'PickupRequest($id, status: ${status.wireValue})';
}
