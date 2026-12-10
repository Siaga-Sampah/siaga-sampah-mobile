import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../test_helpers.dart';

void main() {
  late MockDataSource data;
  late MockCollectionScanRepository scans;

  setUp(() {
    data = createDataSource();
    scans = MockCollectionScanRepository(data, zeroConfig);
  });

  group('MockCollectionScanRepository', () {
    test('lists scans by area and date', () async {
      final area = data.areas[2];

      final all = await scans.getScans(area.id);
      expect(all, hasLength(3));

      final today = await scans.getScans(area.id, date: testNow);
      expect(today, hasLength(2));
    });

    test('starts and completes a scan', () async {
      final area = data.areas[2];
      final collector = data.findUserByRole(Role.collector, areaId: area.id)!;

      expect(await scans.getActiveScan(area.id, collector.id), isNull);

      final started = await scans.startScan(
        areaId: area.id,
        collectorId: collector.id,
        arrivalPhotoPath: 'mock/arrival.jpg',
      );
      expect(started.status, CollectionStatus.inProgress);
      expect(await scans.getActiveScan(area.id, collector.id), started);

      expect(
        () => scans.startScan(
          areaId: area.id,
          collectorId: collector.id,
          arrivalPhotoPath: 'mock/arrival-2.jpg',
        ),
        throwsA(isA<ConflictException>()),
      );

      final completed = await scans.completeScan(
        scanId: started.id,
        completionPhotoPath: 'mock/completion.jpg',
        estimatedVolume: EstimatedVolume.large,
        dominantCategory: WasteCategory.organic,
      );

      expect(completed.status, CollectionStatus.completed);
      expect(completed.volumeLiters, EstimatedVolume.large.capacityLiters);
      expect(completed.dominantCategory, WasteCategory.organic);
      expect(completed.completedAt, isNotNull);
    });

    test('uses an explicit volume when provided', () async {
      final area = data.areas[2];
      final collector = data.findUserByRole(Role.collector, areaId: area.id)!;
      final started = await scans.startScan(
        areaId: area.id,
        collectorId: collector.id,
        arrivalPhotoPath: 'mock/arrival.jpg',
      );

      final completed = await scans.completeScan(
        scanId: started.id,
        completionPhotoPath: 'mock/completion.jpg',
        estimatedVolume: EstimatedVolume.small,
        volumeLiters: 200,
      );

      expect(completed.volumeLiters, 200);
      expect(completed.volumeCubicMeters, closeTo(0.2, 0.0001));
    });

    test('validates photo paths and scan state', () async {
      final area = data.areas[2];
      final collector = data.findUserByRole(Role.collector, areaId: area.id)!;

      expect(
        () => scans.startScan(
          areaId: area.id,
          collectorId: collector.id,
          arrivalPhotoPath: ' ',
        ),
        throwsA(isA<ValidationException>()),
      );

      final completed = data.collectionScans.first;
      expect(
        () => scans.completeScan(
          scanId: completed.id,
          completionPhotoPath: 'mock/completion.jpg',
          estimatedVolume: EstimatedVolume.small,
        ),
        throwsA(isA<ConflictException>()),
      );

      expect(
        () => scans.completeScan(
          scanId: 'missing',
          completionPhotoPath: 'mock/completion.jpg',
          estimatedVolume: EstimatedVolume.small,
        ),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
