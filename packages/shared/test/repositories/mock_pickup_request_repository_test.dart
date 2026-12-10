import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../test_helpers.dart';

void main() {
  late MockDataSource data;
  late MockPickupRequestRepository pickups;

  setUp(() {
    data = createDataSource();
    pickups = MockPickupRequestRepository(data, zeroConfig);
  });

  group('MockPickupRequestRepository', () {
    test('filters by area, status, and day range', () async {
      final area = data.areas[2];

      final all = await pickups.getByArea(area.id);
      expect(all, hasLength(6));
      expect(all.every((request) => request.areaId == area.id), isTrue);

      final submitted = await pickups.getByArea(
        area.id,
        status: PickupStatus.submitted,
      );
      expect(submitted, hasLength(2));

      final today = DateTime(testNow.year, testNow.month, testNow.day);
      final current = await pickups.getByArea(area.id, from: today);
      expect(current, hasLength(4));
      expect(
        current.every((request) => !request.pickupDate.isBefore(today)),
        isTrue,
      );
    });

    test('returns a resident history and today collector tasks', () async {
      final area = data.areas[2];
      final resident = data
          .residentsIn(area.id)
          .firstWhere((user) => user.displayName == 'Budi Santoso');

      final history = await pickups.getForResident(resident.id);
      expect(history, hasLength(2));
      expect(history.first.pickupDate.isAfter(history.last.pickupDate), isTrue);

      final tasks = await pickups.getTodayForCollector(area.id);
      expect(tasks, hasLength(2));
      expect(
        tasks.every((request) => request.status == PickupStatus.scheduled),
        isTrue,
      );
    });

    test('enforces the H-1 rule', () async {
      final resident = data.residentsIn(data.areas[2].id).first;

      expect(
        () => pickups.submitRequest(
          userId: resident.id,
          eventType: 'Pernikahan',
          pickupDate: DateTime(testNow.year, testNow.month, testNow.day),
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('creates a request with resident details', () async {
      final resident = data.residentsIn(data.areas[2].id).first;
      final date = DateTime(
        testNow.year,
        testNow.month,
        testNow.day,
      ).add(const Duration(days: 5));

      final request = await pickups.submitRequest(
        userId: resident.id,
        eventType: ' Syukuran ',
        pickupDate: date,
        notes: '  ',
      );

      expect(request.eventType, 'Syukuran');
      expect(request.userName, resident.displayName);
      expect(request.userAddress, resident.address);
      expect(request.status, PickupStatus.submitted);
      expect(request.notes, isNull);
      expect(request.pickupDate, DateTime(date.year, date.month, date.day));
    });

    test('enforces the 5-per-day quota', () async {
      final resident = data.residentsIn(data.areas[2].id).first;
      final date = DateTime(
        testNow.year,
        testNow.month,
        testNow.day,
      ).add(const Duration(days: 10));

      for (var i = 0; i < PickupPolicy.maxRequestsPerDay; i++) {
        await pickups.submitRequest(
          userId: resident.id,
          eventType: 'Acara $i',
          pickupDate: date,
        );
      }

      expect(await pickups.countForDate(data.areas[2].id, date), 5);
      expect(
        () => pickups.submitRequest(
          userId: resident.id,
          eventType: 'Acara 6',
          pickupDate: date,
        ),
        throwsA(isA<QuotaExceededException>()),
      );
    });

    test('approves and rejects requests', () async {
      final area = data.areas[2];
      final pending = (await pickups.getByArea(
        area.id,
        status: PickupStatus.submitted,
      )).first;

      final approved = await pickups.approve(pending.id);
      expect(approved.status, PickupStatus.scheduled);
      expect(approved.reviewedAt, isNotNull);

      final rejected = await pickups.reject(
        pending.id,
        reason: 'Jadwal bentrok',
      );
      expect(rejected.status, PickupStatus.rejected);
      expect(rejected.rejectionReason, 'Jadwal bentrok');
    });

    test('cannot approve a completed request', () async {
      final completed = data.pickupRequests.firstWhere(
        (request) => request.status == PickupStatus.completed,
      );

      expect(
        () => pickups.approve(completed.id),
        throwsA(isA<ConflictException>()),
      );
    });

    test('collector completes only scheduled requests', () async {
      final scheduled = data.pickupRequests.firstWhere(
        (request) => request.status == PickupStatus.scheduled,
      );
      final collector = data.findUserByRole(Role.collector)!;

      final completed = await pickups.complete(scheduled.id);
      expect(completed.status, PickupStatus.completed);
      expect(completed.completedBy, collector.id);
      expect(completed.completedAt, isNotNull);

      expect(
        () => pickups.complete(scheduled.id),
        throwsA(isA<ConflictException>()),
      );
    });

    test('rejects an already completed request', () async {
      final completed = data.pickupRequests.firstWhere(
        (request) => request.status == PickupStatus.completed,
      );

      expect(
        () => pickups.complete(completed.id),
        throwsA(isA<ConflictException>()),
      );
    });

    test('throws for unknown requests', () async {
      expect(
        () => pickups.approve('missing'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}