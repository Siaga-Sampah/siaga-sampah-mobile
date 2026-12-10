import 'enums.dart';

/// A collector's start/finish routine scan with live photo proof and volume.
final class CollectionScan {
  const CollectionScan({
    required this.id,
    required this.areaId,
    required this.userId,
    required this.startedAt,
    required this.startPhotoKey,
    required this.status,
    this.completedAt,
    this.completionPhotoKey,
    this.estimatedVolume,
    this.volumeLiters,
    this.dominantCategory,
  });

  final String id;
  final String areaId;
  final String userId;
  final DateTime startedAt;

  /// Live camera photo filename (gallery disabled).
  final String startPhotoKey;

  final DateTime? completedAt;

  /// Live camera photo filename, set only at `02 Selesai`.
  final String? completionPhotoKey;

  final EstimatedVolume? estimatedVolume;
  final int? volumeLiters;
  final WasteCategory? dominantCategory;
  final CollectionStatus status;

  double? get volumeCubicMeters =>
      volumeLiters == null ? null : volumeLiters! / 1000;

  CollectionScan copyWith({
    String? id,
    String? areaId,
    String? userId,
    DateTime? startedAt,
    String? startPhotoKey,
    DateTime? completedAt,
    String? completionPhotoKey,
    EstimatedVolume? estimatedVolume,
    int? volumeLiters,
    WasteCategory? dominantCategory,
    CollectionStatus? status,
  }) {
    return CollectionScan(
      id: id ?? this.id,
      areaId: areaId ?? this.areaId,
      userId: userId ?? this.userId,
      startedAt: startedAt ?? this.startedAt,
      startPhotoKey: startPhotoKey ?? this.startPhotoKey,
      completedAt: completedAt ?? this.completedAt,
      completionPhotoKey: completionPhotoKey ?? this.completionPhotoKey,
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
      other.userId == userId &&
      other.startedAt == startedAt &&
      other.startPhotoKey == startPhotoKey &&
      other.completedAt == completedAt &&
      other.completionPhotoKey == completionPhotoKey &&
      other.estimatedVolume == estimatedVolume &&
      other.volumeLiters == volumeLiters &&
      other.dominantCategory == dominantCategory &&
      other.status == status;

  @override
  int get hashCode => Object.hash(
    id,
    areaId,
    userId,
    startedAt,
    startPhotoKey,
    completedAt,
    completionPhotoKey,
    estimatedVolume,
    volumeLiters,
    dominantCategory,
    status,
  );

  @override
  String toString() => 'CollectionScan($id, status: ${status.wireValue})';
}
