import 'package:core/core.dart';

import '../models/area.dart';
import '../models/cash_handover.dart';
import '../models/collection_scan.dart';
import '../models/dues_payment.dart';
import '../models/enums.dart';
import '../models/pickup_request.dart';
import '../models/user_profile.dart';

/// In-memory seeded store shared by all mock repositories in one app session.
final class MockDataSource {
  MockDataSource({
    required this.clock,
    List<Area>? areas,
    List<UserProfile>? users,
    List<PickupRequest>? pickupRequests,
    List<CollectionScan>? collectionScans,
    List<DuesPayment>? duesPayments,
    List<CashHandover>? cashHandovers,
    Map<String, String>? unassignedResidentQrCodes,
    this.currentUser,
  }) : areas = areas ?? [],
       users = users ?? [],
       pickupRequests = pickupRequests ?? [],
       collectionScans = collectionScans ?? [],
       duesPayments = duesPayments ?? [],
       cashHandovers = cashHandovers ?? [],
       unassignedResidentQrCodes = unassignedResidentQrCodes ?? {};

  /// Default monthly dues amount used by the seeded data.
  static const int monthlyDuesAmount = 25000;

  /// Deterministic seeded store for an RT neighborhood.
  ///
  /// Pass [now] (or a [clock]) in tests to keep date-dependent rules stable.
  factory MockDataSource.seeded({DateTime? now, DateTime Function()? clock}) {
    final effectiveClock = clock ?? (now == null ? DateTime.now : () => now);
    final seedNow = now ?? effectiveClock();
    final today = DateTime(seedNow.year, seedNow.month, seedNow.day);
    final period = MonthYear.fromDate(today);
    final lastMonth = period.previous();

    String id(String prefix, int sequence) =>
        '$prefix-0000-4000-8000-${sequence.toString().padLeft(12, '0')}';
    DateTime at(DateTime day, int hour, [int minute = 0]) =>
        DateTime(day.year, day.month, day.day, hour, minute);

    final area1Id = id('10000000', 1);
    final area2Id = id('10000000', 2);
    final area3Id = id('10000000', 3);
    final area1Qr = id('11000000', 1);
    final area2Qr = id('11000000', 2);
    final area3Qr = id('11000000', 3);
    final collector1Qr = id('12000000', 1);
    final collector2Qr = id('12000000', 2);
    final collector3Qr = id('12000000', 3);

    final adminId = id('20000000', 0);
    final leaderId = id('20000000', 1);
    final collectorId = id('20000000', 2);
    final budiId = id('30000000', 1);
    final sitiId = id('30000000', 2);
    final agusId = id('30000000', 3);
    final rinaId = id('30000000', 4);
    final dewiId = id('30000000', 5);
    final unassignedResidentQr = id('31000000', 1);

    final areas = [
      Area(
        id: area1Id,
        rtNo: '01',
        rwNo: '02',
        kelurahan: 'Melati',
        kecamatan: 'Sukamaju',
        city: 'Kota Bekasi',
        areaId: area1Qr,
        collectorIds: [collector1Qr],
      ),
      Area(
        id: area2Id,
        rtNo: '02',
        rwNo: '02',
        kelurahan: 'Melati',
        kecamatan: 'Sukamaju',
        city: 'Kota Bekasi',
        areaId: area2Qr,
        collectorIds: [collector2Qr],
      ),
      Area(
        id: area3Id,
        rtNo: '03',
        rwNo: '02',
        kelurahan: 'Melati',
        kecamatan: 'Sukamaju',
        city: 'Kota Bekasi',
        areaId: area3Qr,
        collectorIds: [collector3Qr],
      ),
    ];

    final users = [
      UserProfile(id: adminId, role: Role.admin, name: 'Super Admin'),
      UserProfile(
        id: leaderId,
        role: Role.leader,
        name: 'Hendra Wijaya',
        areaId: area3Id,
      ),
      UserProfile(
        id: collectorId,
        role: Role.collector,
        name: 'Andi Pratama',
        areaId: area3Id,
      ),
      UserProfile(
        id: budiId,
        role: Role.resident,
        name: 'Budi Santoso',
        areaId: area3Id,
        blockAddress: 'Blok A2 No. 05',
        familyCount: 4,
      ),
      UserProfile(
        id: sitiId,
        role: Role.resident,
        name: 'Siti Aminah',
        areaId: area3Id,
        blockAddress: 'Blok B1 No. 12',
        familyCount: 3,
      ),
      UserProfile(
        id: agusId,
        role: Role.resident,
        name: 'Agus Wijaya',
        areaId: area3Id,
        blockAddress: 'Blok C3 No. 08',
        familyCount: 5,
      ),
      UserProfile(
        id: rinaId,
        role: Role.resident,
        name: 'Rina Marlina',
        areaId: area3Id,
        blockAddress: 'Blok A4 No. 02',
        familyCount: 2,
      ),
      UserProfile(
        id: dewiId,
        role: Role.resident,
        name: 'Dewi Lestari',
        areaId: area3Id,
        blockAddress: 'Blok B2 No. 03',
        familyCount: 4,
      ),
    ];

    final pickupRequests = [
      PickupRequest(
        id: id('50000000', 1),
        areaId: area3Id,
        residentId: budiId,
        residentName: 'Budi Santoso',
        address: 'Blok A2 No. 05',
        eventType: 'Pernikahan',
        pickupDate: today,
        pickupTime: '08.00 WIB',
        notes: 'Sampah sisa acara sekitar 5 kantong.',
        status: PickupStatus.scheduled,
        createdAt: today.subtract(const Duration(days: 2)),
      ),
      PickupRequest(
        id: id('50000000', 2),
        areaId: area3Id,
        residentId: sitiId,
        residentName: 'Siti Aminah',
        address: 'Blok B1 No. 12',
        eventType: 'Ulang tahun',
        pickupDate: today,
        pickupTime: '15.00 WIB',
        status: PickupStatus.scheduled,
        createdAt: today.subtract(const Duration(days: 2)),
      ),
      PickupRequest(
        id: id('50000000', 3),
        areaId: area3Id,
        residentId: agusId,
        residentName: 'Agus Wijaya',
        address: 'Blok C3 No. 08',
        eventType: 'Pengajian',
        pickupDate: today.add(const Duration(days: 1)),
        pickupTime: '09.00 WIB',
        notes: 'Mohon diambil pagi.',
        status: PickupStatus.submitted,
        createdAt: today.subtract(const Duration(days: 1)),
      ),
      PickupRequest(
        id: id('50000000', 4),
        areaId: area3Id,
        residentId: rinaId,
        residentName: 'Rina Marlina',
        address: 'Blok A4 No. 02',
        eventType: 'Syukuran',
        pickupDate: today.add(const Duration(days: 1)),
        pickupTime: '13.00 WIB',
        status: PickupStatus.submitted,
        createdAt: today.subtract(const Duration(days: 1)),
      ),
      PickupRequest(
        id: id('50000000', 5),
        areaId: area3Id,
        residentId: dewiId,
        residentName: 'Dewi Lestari',
        address: 'Blok B2 No. 03',
        eventType: 'Kerja Bakti',
        pickupDate: today.subtract(const Duration(days: 1)),
        pickupTime: '07.30 WIB',
        status: PickupStatus.completed,
        createdAt: today.subtract(const Duration(days: 4)),
      ),
      PickupRequest(
        id: id('50000000', 6),
        areaId: area3Id,
        residentId: budiId,
        residentName: 'Budi Santoso',
        address: 'Blok A2 No. 05',
        eventType: 'Rapat Warga',
        pickupDate: today.subtract(const Duration(days: 2)),
        pickupTime: '20.00 WIB',
        status: PickupStatus.rejected,
        createdAt: today.subtract(const Duration(days: 5)),
        reviewedAt: today.subtract(const Duration(days: 3)),
        rejectionReason: 'Jadwal bentrok dengan pengangkutan rutin.',
      ),
    ];

    final collectionScans = [
      CollectionScan(
        id: id('60000000', 1),
        areaId: area3Id,
        collectorId: collectorId,
        startedAt: at(today, 7),
        arrivalPhotoPath: 'mock/arrival_today_1.jpg',
        completedAt: at(today, 8),
        completionPhotoPath: 'mock/completion_today_1.jpg',
        estimatedVolume: EstimatedVolume.large,
        volumeLiters: EstimatedVolume.large.capacityLiters,
        dominantCategory: WasteCategory.organic,
        status: CollectionStatus.completed,
      ),
      CollectionScan(
        id: id('60000000', 2),
        areaId: area3Id,
        collectorId: collectorId,
        startedAt: at(today, 9),
        arrivalPhotoPath: 'mock/arrival_today_2.jpg',
        completedAt: at(today, 10),
        completionPhotoPath: 'mock/completion_today_2.jpg',
        estimatedVolume: EstimatedVolume.medium,
        volumeLiters: EstimatedVolume.medium.capacityLiters,
        dominantCategory: WasteCategory.mixed,
        status: CollectionStatus.completed,
      ),
      CollectionScan(
        id: id('60000000', 3),
        areaId: area3Id,
        collectorId: collectorId,
        startedAt: at(lastMonth.start.add(const Duration(days: 14)), 8),
        arrivalPhotoPath: 'mock/arrival_last_month.jpg',
        completedAt: at(lastMonth.start.add(const Duration(days: 14)), 9),
        completionPhotoPath: 'mock/completion_last_month.jpg',
        estimatedVolume: EstimatedVolume.large,
        volumeLiters: EstimatedVolume.large.capacityLiters,
        dominantCategory: WasteCategory.inorganic,
        status: CollectionStatus.completed,
      ),
    ];

    final duesPayments = [
      DuesPayment(
        id: id('40000000', 1),
        areaId: area3Id,
        residentId: budiId,
        residentName: 'Budi Santoso',
        period: period,
        amount: monthlyDuesAmount,
        method: PaymentMethod.cash,
        status: PaymentStatus.paid,
        paidAt: at(today, 9),
        confirmedAt: at(today, 10),
      ),
      DuesPayment(
        id: id('40000000', 2),
        areaId: area3Id,
        residentId: sitiId,
        residentName: 'Siti Aminah',
        period: period,
        amount: monthlyDuesAmount,
        method: PaymentMethod.cash,
        status: PaymentStatus.pendingConfirmation,
        token: cashToken(period, 1),
        paidAt: at(today, 9, 20),
      ),
      DuesPayment(
        id: id('40000000', 3),
        areaId: area3Id,
        residentId: agusId,
        residentName: 'Agus Wijaya',
        period: period,
        amount: monthlyDuesAmount,
        method: PaymentMethod.cash,
        status: PaymentStatus.unpaid,
      ),
      DuesPayment(
        id: id('40000000', 4),
        areaId: area3Id,
        residentId: rinaId,
        residentName: 'Rina Marlina',
        period: period,
        amount: monthlyDuesAmount,
        method: PaymentMethod.cash,
        status: PaymentStatus.paid,
        paidAt: at(today, 11),
        confirmedAt: at(today, 12),
      ),
      DuesPayment(
        id: id('40000000', 5),
        areaId: area3Id,
        residentId: dewiId,
        residentName: 'Dewi Lestari',
        period: period,
        amount: monthlyDuesAmount,
        method: PaymentMethod.cash,
        status: PaymentStatus.unpaid,
      ),
      for (var index = 0; index < 5; index++)
        DuesPayment(
          id: id('40000000', 6 + index),
          areaId: area3Id,
          residentId: users[3 + index].id,
          residentName: users[3 + index].displayName,
          period: lastMonth,
          amount: monthlyDuesAmount,
          method: PaymentMethod.cash,
          status: PaymentStatus.paid,
          paidAt: at(lastMonth.start.add(const Duration(days: 4)), 9),
          confirmedAt: at(lastMonth.start.add(const Duration(days: 5)), 9),
        ),
    ];

    final cashHandovers = [
      CashHandover(
        id: id('70000000', 1),
        areaId: area3Id,
        leaderId: leaderId,
        collectorId: collectorId,
        nominal: 650000,
        proofPhotoPath: 'mock/handover_waiting.jpg',
        status: HandoverStatus.waitingConfirmation,
        submittedAt: today.subtract(const Duration(days: 1)),
      ),
      CashHandover(
        id: id('70000000', 2),
        areaId: area3Id,
        leaderId: leaderId,
        collectorId: collectorId,
        nominal: 500000,
        proofPhotoPath: 'mock/handover_confirmed.jpg',
        status: HandoverStatus.confirmed,
        submittedAt: lastMonth.start.add(const Duration(days: 20)),
        confirmedAt: lastMonth.start.add(const Duration(days: 21)),
      ),
    ];

    return MockDataSource(
      clock: effectiveClock,
      areas: areas,
      users: users,
      pickupRequests: pickupRequests,
      collectionScans: collectionScans,
      duesPayments: duesPayments,
      cashHandovers: cashHandovers,
      unassignedResidentQrCodes: {unassignedResidentQr: area3Id},
    );
  }

  final DateTime Function() clock;

  DateTime get now => clock();

  final List<Area> areas;
  final List<UserProfile> users;
  final List<PickupRequest> pickupRequests;
  final List<CollectionScan> collectionScans;
  final List<DuesPayment> duesPayments;
  final List<CashHandover> cashHandovers;

  /// Unassigned `ResidentID` QR -> Area id.
  final Map<String, String> unassignedResidentQrCodes;

  UserProfile? currentUser;

  /// `TUN-YYMM-NNN` cash token.
  static String cashToken(MonthYear period, int sequence) {
    final year = (period.year % 100).toString().padLeft(2, '0');
    final month = period.month.toString().padLeft(2, '0');
    return 'TUN-$year$month-${sequence.toString().padLeft(3, '0')}';
  }

  Area? findAreaById(String id) {
    for (final area in areas) {
      if (area.id == id) return area;
    }
    return null;
  }

  Area? findAreaByAreaQr(String qr) {
    for (final area in areas) {
      if (area.areaId == qr) return area;
    }
    return null;
  }

  Area? findAreaByCollectorQr(String qr) {
    for (final area in areas) {
      if (area.collectorIds.contains(qr)) return area;
    }
    return null;
  }

  UserProfile? findUserById(String id) {
    for (final user in users) {
      if (user.id == id) return user;
    }
    return null;
  }

  UserProfile? findUserByRole(Role role, {String? areaId}) {
    for (final user in users) {
      if (user.role == role && (areaId == null || user.areaId == areaId)) {
        return user;
      }
    }
    return null;
  }

  List<UserProfile> residentsIn(String areaId) {
    final residents =
        users
            .where(
              (user) => user.role == Role.resident && user.areaId == areaId,
            )
            .toList()
          ..sort((a, b) => a.displayName.compareTo(b.displayName));
    return residents;
  }

  DuesPayment? findDuesByToken(String token) {
    for (final payment in duesPayments) {
      if (payment.token == token) return payment;
    }
    return null;
  }
}
