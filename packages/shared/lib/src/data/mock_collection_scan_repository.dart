import 'package:core/core.dart';

import '../models/collection_scan.dart';
import '../models/enums.dart';
import '../repositories/collection_scan_repository.dart';
import 'mock_behavior_config.dart';
import 'mock_data_source.dart';

/// Seeded collector scans with camera-proof and volume validation.
final class MockCollectionScanRepository implements CollectionScanRepository {
  MockCollectionScanRepository(this._dataSource, this._config);

  final MockDataSource _dataSource;
  final MockBehaviorConfig _config;

  @override
  Future<List<CollectionScan>> getScans(String areaId, {DateTime? date}) async {
    await _config.simulate();
    final scans =
        _dataSource.collectionScans
            .where((scan) => scan.areaId == areaId)
            .where(
              (scan) =>
                  date == null ||
                  _isSameDate(scan.completedAt ?? scan.startedAt, date),
            )
            .toList()
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return List.unmodifiable(scans);
  }

  @override
  Future<CollectionScan?> getActiveScan(
    String areaId,
    String collectorId,
  ) async {
    await _config.simulate();
    for (final scan in _dataSource.collectionScans) {
      if (scan.areaId == areaId &&
          scan.collectorId == collectorId &&
          scan.status == CollectionStatus.inProgress) {
        return scan;
      }
    }
    return null;
  }

  @override
  Future<CollectionScan> startScan({
    required String areaId,
    required String collectorId,
    required String arrivalPhotoPath,
  }) async {
    await _config.simulate();
    if (arrivalPhotoPath.trim().isEmpty) {
      throw const ValidationException(
        'Foto gerobak awal wajib diambil.',
        fieldErrors: {'arrivalPhotoPath': 'Foto gerobak awal wajib diambil.'},
      );
    }
    if (_dataSource.findAreaById(areaId) == null) {
      throw const NotFoundException('Area tidak ditemukan.');
    }
    final collector = _dataSource.findUserById(collectorId);
    if (collector == null || collector.role != Role.collector) {
      throw const NotFoundException('Akun petugas tidak ditemukan.');
    }
    for (final scan in _dataSource.collectionScans) {
      if (scan.areaId == areaId &&
          scan.collectorId == collectorId &&
          scan.status == CollectionStatus.inProgress) {
        throw const ConflictException(
          'Masih ada tugas yang sedang berlangsung.',
        );
      }
    }

    final scan = CollectionScan(
      id: Uuid.v4(),
      areaId: areaId,
      collectorId: collectorId,
      startedAt: _dataSource.now,
      arrivalPhotoPath: arrivalPhotoPath,
      status: CollectionStatus.inProgress,
    );
    _dataSource.collectionScans.add(scan);
    return scan;
  }

  @override
  Future<CollectionScan> completeScan({
    required String scanId,
    required String completionPhotoPath,
    required EstimatedVolume estimatedVolume,
    int? volumeLiters,
    WasteCategory? dominantCategory,
  }) async {
    await _config.simulate();
    if (completionPhotoPath.trim().isEmpty) {
      throw const ValidationException(
        'Foto hasil angkut wajib diambil.',
        fieldErrors: {
          'completionPhotoPath': 'Foto hasil angkut wajib diambil.',
        },
      );
    }
    final scan = _find(scanId);
    if (scan.status != CollectionStatus.inProgress) {
      throw const ConflictException('Tugas sudah selesai.');
    }
    final updated = scan.copyWith(
      completedAt: _dataSource.now,
      completionPhotoPath: completionPhotoPath,
      estimatedVolume: estimatedVolume,
      volumeLiters: volumeLiters ?? estimatedVolume.capacityLiters,
      dominantCategory: dominantCategory,
      status: CollectionStatus.completed,
    );
    _dataSource.collectionScans[_dataSource.collectionScans.indexOf(scan)] =
        updated;
    return updated;
  }

  CollectionScan _find(String id) {
    for (final scan in _dataSource.collectionScans) {
      if (scan.id == id) return scan;
    }
    throw const NotFoundException('Data scan tidak ditemukan.');
  }

  bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
