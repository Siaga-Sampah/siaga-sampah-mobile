import 'enums.dart';

/// A collector's start/finish scan with live photo proof and volume estimate.
final class CollectionScan {
  const CollectionScan({
    required this.id,
    required this.areaId,
    required this.collectorId,
    required this.startedAt,
    required this.arrivalPhotoPath,
    required this.status,
    this.completedAt,
    this.completionPhotoPath,
    this.estimatedVolume,
    this.volumeLiters,
    this.dominantCategory,
  });

  final String id;
  final String areaId;
  final String collectorId;
  final DateTime startedAt;

  /// Live camera photo path (gallery disabled).
  final String arrivalPhotoPath;

  final DateTime? completedAt;

  /// Live camera photo path (gallery disabled).
  final String? completionPhotoPath;

  final EstimatedVolume? estimatedVolume;
  final int? volumeLiters;
  final WasteCategory? dominantCategory;
  final CollectionStatus status;

  double? get volumeCubicMeters =>
      volumeLiters == null ? null : volumeLiters! / 1000;

  CollectionScan copyWith({
    String? id,
    String? areaId,
    String? collectorId,
    DateTime? startedAt,
    String? arrivalPhotoPath,
    DateTime? completedAt,
    String? completionPhotoPath,
    EstimatedVolume? estimatedVolume,
    int? volumeLiters,
    WasteCategory? dominantCategory,
    CollectionStatus? status,
  }) {
    return CollectionScan(
      id: id ?? this.id,
      areaId: areaId ?? this.areaId,
      collectorId: collectorId ?? this.collectorId,
      startedAt: startedAt ?? this.startedAt,
      arrivalPhotoPath: arrivalPhotoPath ?? this.arrivalPhotoPath,
      completedAt: completedAt ?? this.completedAt,
      completionPhotoPath: completionPhotoPath ?? this.completionPhotoPath,
      estimatedVolume: estimatedVolume ?? this.estimatedVolume,
      volumeLiters: volumeLiters ?? this.volumeLiters,
      dominantCategory: dominantCategory ?? this.dominantCategory,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CollectionScan &&
      other.id == id &&
      other.areaId == areaId &&
      other.collectorId == collectorId &&
      other.startedAt == startedAt &&
      other.arrivalPhotoPath == arrivalPhotoPath &&
      other.completedAt == completedAt &&
      other.completionPhotoPath == completionPhotoPath &&
      other.estimatedVolume == estimatedVolume &&
      other.volumeLiters == volumeLiters &&
      other.dominantCategory == dominantCategory &&
      other.status == status;

  @override
  int get hashCode => Object.hash(
    id,
    areaId,
    collectorId,
    startedAt,
    arrivalPhotoPath,
    completedAt,
    completionPhotoPath,
    estimatedVolume,
    volumeLiters,
    dominantCategory,
    status,
  );

  @override
  String toString() => 'CollectionScan($id, status: ${status.wireValue})';
}
