import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('Area', () {
    const area = Area(
      id: 'area-1',
      rtNo: '03',
      rwNo: '02',
      kelurahan: 'Melati',
      kecamatan: 'Sukamaju',
      city: 'Kota Bekasi',
      areaId: 'area-qr',
      collectorIds: ['collector-qr'],
    );

    test('exposes labels and copyWith', () {
      expect(area.rtLabel, 'RT 03');
      expect(area.wilayahLabel, 'RT 03 - Wilayah Melati');

      final updated = area.copyWith(rtNo: '04');
      expect(updated.rtNo, '04');
      expect(updated.collectorIds, area.collectorIds);
    });

    test('uses value equality including collector lists', () {
      const same = Area(
        id: 'area-1',
        rtNo: '03',
        rwNo: '02',
        kelurahan: 'Melati',
        kecamatan: 'Sukamaju',
        city: 'Kota Bekasi',
        areaId: 'area-qr',
        collectorIds: ['collector-qr'],
      );
      const different = Area(
        id: 'area-1',
        rtNo: '03',
        rwNo: '02',
        kelurahan: 'Melati',
        kecamatan: 'Sukamaju',
        city: 'Kota Bekasi',
        areaId: 'area-qr',
        collectorIds: ['other'],
      );

      expect(area, same);
      expect(area, isNot(different));
    });
  });

  group('UserProfile', () {
    test('detects completion and provides a display name', () {
      const resident = UserProfile(id: 'r1', role: Role.resident);
      expect(resident.isProfileComplete, isFalse);
      expect(resident.displayName, 'resident');

      final complete = resident.copyWith(
        name: 'Budi Santoso',
        blockAddress: 'Blok A2 No. 05',
        familyCount: 4,
      );
      expect(complete.isProfileComplete, isTrue);
      expect(complete.displayName, 'Budi Santoso');
      expect(complete.familyCount, 4);
    });
  });

  group('EstimatedVolume', () {
    test('maps liter capacity to the approved enum', () {
      expect(EstimatedVolume.small.capacityLiters, 120);
      expect(EstimatedVolume.medium.capacityLiters, 320);
      expect(EstimatedVolume.large.capacityLiters, 450);
      expect(EstimatedVolume.extraLarge.capacityLiters, 800);
      expect(EstimatedVolume.small.cubicMeters, closeTo(0.12, 0.0001));
    });

    test('fromLiters picks the smallest fitting category', () {
      expect(EstimatedVolume.fromLiters(0), EstimatedVolume.small);
      expect(EstimatedVolume.fromLiters(120), EstimatedVolume.small);
      expect(EstimatedVolume.fromLiters(121), EstimatedVolume.medium);
      expect(EstimatedVolume.fromLiters(320), EstimatedVolume.medium);
      expect(EstimatedVolume.fromLiters(321), EstimatedVolume.large);
      expect(EstimatedVolume.fromLiters(450), EstimatedVolume.large);
      expect(EstimatedVolume.fromLiters(451), EstimatedVolume.extraLarge);
      expect(EstimatedVolume.fromLiters(900), EstimatedVolume.extraLarge);
    });
  });

  group('status helpers', () {
    test('final pickup and settled payment states', () {
      expect(PickupStatus.completed.isFinal, isTrue);
      expect(PickupStatus.rejected.isFinal, isTrue);
      expect(PickupStatus.scheduled.isFinal, isFalse);
      expect(PaymentStatus.paid.isSettled, isTrue);
      expect(PaymentStatus.rejected.isSettled, isTrue);
      expect(PaymentStatus.pendingConfirmation.isSettled, isFalse);
    });
  });
}
