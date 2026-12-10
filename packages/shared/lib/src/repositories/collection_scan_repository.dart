import '../models/collection_scan.dart';
import '../models/enums.dart';

/// Collector routine start/finish scans with photo proof and volume estimation.
abstract interface class CollectionScanRepository {
  Future<List<CollectionScan>> getScans(String areaId, {DateTime? date});

  Future<CollectionScan?> getActiveScan(String areaId, String collectorId);

  Future<CollectionScan> startScan({
    required String areaId,
    required String collectorId,
    required String startPhotoKey,
  });

  Future<CollectionScan> completeScan({
    required String scanId,
    required String completionPhotoKey,
    required EstimatedVolume estimatedVolume,
    int? volumeLiters,
    WasteCategory? dominantCategory,
  });
}
