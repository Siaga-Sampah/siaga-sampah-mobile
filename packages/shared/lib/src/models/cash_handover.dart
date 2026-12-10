import 'enums.dart';

/// Cash deposit handed over from the Leader to the Collector.
final class CashHandover {
  const CashHandover({
    required this.id,
    required this.areaId,
    required this.leaderId,
    required this.collectorId,
    required this.nominal,
    required this.proofPhotoPath,
    required this.status,
    required this.submittedAt,
    this.confirmedAt,
  });

  final String id;
  final String areaId;
  final String leaderId;
  final String collectorId;
  final int nominal;
  final String proofPhotoPath;
  final HandoverStatus status;
  final DateTime submittedAt;
  final DateTime? confirmedAt;

  CashHandover copyWith({
    String? id,
    String? areaId,
    String? leaderId,
    String? collectorId,
    int? nominal,
    String? proofPhotoPath,
    HandoverStatus? status,
    DateTime? submittedAt,
    DateTime? confirmedAt,
  }) {
    return CashHandover(
      id: id ?? this.id,
      areaId: areaId ?? this.areaId,
      leaderId: leaderId ?? this.leaderId,
      collectorId: collectorId ?? this.collectorId,
      nominal: nominal ?? this.nominal,
      proofPhotoPath: proofPhotoPath ?? this.proofPhotoPath,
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
      other.leaderId == leaderId &&
      other.collectorId == collectorId &&
      other.nominal == nominal &&
      other.proofPhotoPath == proofPhotoPath &&
      other.status == status &&
      other.submittedAt == submittedAt &&
      other.confirmedAt == confirmedAt;

  @override
  int get hashCode => Object.hash(
    id,
    areaId,
    leaderId,
    collectorId,
    nominal,
    proofPhotoPath,
    status,
    submittedAt,
    confirmedAt,
  );

  @override
  String toString() =>
      'CashHandover($id, nominal: $nominal, status: ${status.wireValue})';
}
