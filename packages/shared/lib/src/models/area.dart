import 'package:flutter/foundation.dart';

/// A neighborhood area (RT) managed by the Administrator.
final class Area {
  const Area({
    required this.id,
    required this.rtNo,
    required this.rwNo,
    required this.kelurahan,
    required this.kecamatan,
    required this.city,
    required this.areaId,
    required this.collectorIds,
    this.isActive = true,
  });

  final String id;
  final String rtNo;
  final String rwNo;
  final String kelurahan;
  final String kecamatan;
  final String city;

  /// UUID encoded in the `AreaID` QR.
  final String areaId;

  /// UUIDs encoded in `CollectorID` QRs (one in MVP).
  final List<String> collectorIds;

  final bool isActive;

  String get rtLabel => 'RT $rtNo';

  String get wilayahLabel => 'RT $rtNo - Wilayah $kelurahan';

  Area copyWith({
    String? id,
    String? rtNo,
    String? rwNo,
    String? kelurahan,
    String? kecamatan,
    String? city,
    String? areaId,
    List<String>? collectorIds,
    bool? isActive,
  }) {
    return Area(
      id: id ?? this.id,
      rtNo: rtNo ?? this.rtNo,
      rwNo: rwNo ?? this.rwNo,
      kelurahan: kelurahan ?? this.kelurahan,
      kecamatan: kecamatan ?? this.kecamatan,
      city: city ?? this.city,
      areaId: areaId ?? this.areaId,
      collectorIds: collectorIds ?? this.collectorIds,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Area &&
      other.id == id &&
      other.rtNo == rtNo &&
      other.rwNo == rwNo &&
      other.kelurahan == kelurahan &&
      other.kecamatan == kecamatan &&
      other.city == city &&
      other.areaId == areaId &&
      listEquals(other.collectorIds, collectorIds) &&
      other.isActive == isActive;

  @override
  int get hashCode => Object.hash(
    id,
    rtNo,
    rwNo,
    kelurahan,
    kecamatan,
    city,
    areaId,
    Object.hashAll(collectorIds),
    isActive,
  );

  @override
  String toString() => 'Area($rtLabel, areaId: $areaId)';
}
