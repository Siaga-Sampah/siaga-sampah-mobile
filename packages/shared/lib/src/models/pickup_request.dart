import 'enums.dart';

/// An additional/event pickup request submitted by a resident.
final class PickupRequest {
  const PickupRequest({
    required this.id,
    required this.areaId,
    required this.residentId,
    required this.residentName,
    required this.address,
    required this.eventType,
    required this.pickupDate,
    required this.pickupTime,
    required this.status,
    required this.createdAt,
    this.notes,
    this.reviewedAt,
    this.rejectionReason,
  });

  final String id;
  final String areaId;
  final String residentId;
  final String residentName;
  final String address;
  final String eventType;
  final DateTime pickupDate;
  final String pickupTime;
  final String? notes;
  final PickupStatus status;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String? rejectionReason;

  PickupRequest copyWith({
    String? id,
    String? areaId,
    String? residentId,
    String? residentName,
    String? address,
    String? eventType,
    DateTime? pickupDate,
    String? pickupTime,
    String? notes,
    PickupStatus? status,
    DateTime? createdAt,
    DateTime? reviewedAt,
    String? rejectionReason,
  }) {
    return PickupRequest(
      id: id ?? this.id,
      areaId: areaId ?? this.areaId,
      residentId: residentId ?? this.residentId,
      residentName: residentName ?? this.residentName,
      address: address ?? this.address,
      eventType: eventType ?? this.eventType,
      pickupDate: pickupDate ?? this.pickupDate,
      pickupTime: pickupTime ?? this.pickupTime,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PickupRequest &&
      other.id == id &&
      other.areaId == areaId &&
      other.residentId == residentId &&
      other.residentName == residentName &&
      other.address == address &&
      other.eventType == eventType &&
      other.pickupDate == pickupDate &&
      other.pickupTime == pickupTime &&
      other.notes == notes &&
      other.status == status &&
      other.createdAt == createdAt &&
      other.reviewedAt == reviewedAt &&
      other.rejectionReason == rejectionReason;

  @override
  int get hashCode => Object.hash(
    id,
    areaId,
    residentId,
    residentName,
    address,
    eventType,
    pickupDate,
    pickupTime,
    notes,
    status,
    createdAt,
    reviewedAt,
    rejectionReason,
  );

  @override
  String toString() => 'PickupRequest($id, status: ${status.wireValue})';
}
