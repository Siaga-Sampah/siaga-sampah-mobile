import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../test_helpers.dart';

void main() {
  late MockDataSource data;
  late MockCashHandoverRepository handovers;

  setUp(() {
    data = createDataSource();
    handovers = MockCashHandoverRepository(data, zeroConfig);
  });

  group('MockCashHandoverRepository', () {
    test('lists handovers and finds the pending one', () async {
      final area = data.areas[2];

      final all = await handovers.getByArea(area.id);
      expect(all, hasLength(2));

      final pending = await handovers.getPendingForCollector(area.id);
      expect(pending?.status, HandoverStatus.waitingConfirmation);
      expect(pending?.nominal, 650000);
    });

    test('submits and confirms a handover', () async {
      final area = data.areas[2];
      final leader = data.findUserByRole(Role.leader, areaId: area.id)!;
      final collector = data.findUserByRole(Role.collector, areaId: area.id)!;

      final submitted = await handovers.submitHandover(
        areaId: area.id,
        leaderId: leader.id,
        collectorId: collector.id,
        nominal: 125000,
        proofPhotoPath: 'mock/proof.jpg',
      );
      expect(submitted.status, HandoverStatus.waitingConfirmation);

      final confirmed = await handovers.confirmHandover(submitted.id);
      expect(confirmed.status, HandoverStatus.confirmed);
      expect(confirmed.confirmedAt, isNotNull);

      expect(
        () => handovers.confirmHandover(submitted.id),
        throwsA(isA<ConflictException>()),
      );
    });

    test('validates nominal and proof photo', () async {
      final area = data.areas[2];
      final leader = data.findUserByRole(Role.leader, areaId: area.id)!;
      final collector = data.findUserByRole(Role.collector, areaId: area.id)!;

      expect(
        () => handovers.submitHandover(
          areaId: area.id,
          leaderId: leader.id,
          collectorId: collector.id,
          nominal: 0,
          proofPhotoPath: 'mock/proof.jpg',
        ),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => handovers.submitHandover(
          areaId: area.id,
          leaderId: leader.id,
          collectorId: collector.id,
          nominal: 1000,
          proofPhotoPath: ' ',
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('throws when confirming an unknown handover', () async {
      expect(
        () => handovers.confirmHandover('missing'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
