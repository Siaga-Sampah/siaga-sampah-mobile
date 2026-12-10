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
    this.currentUser,
  }) : areas = areas ?? [],
       users = users ?? [],
       pickupRequests = pickupRequests ?? [],
       collectionScans = collectionScans ?? [],
       duesPayments = duesPayments ?? [],
       cashHandovers = cashHandovers ?? [];

  /// Default monthly dues amount used by the seeded data.
  static const int monthlyDuesAmount = 25000;

  /// Deterministic seeded store for an RT neighborhood.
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
    final adminProfileId = id('21000000', 0);
    final leaderId = id('20000000', 1);
    final leaderProfileId = id('22000000', 1);
    final leaderQr = id('22100000', 1);
    final collectorId = id('20000000', 2);
    final collectorProfileId = id('23000000', 2);
    final budiId = id('30000000', 1);
    final sitiId = id('30000000', 2);
    final agusId = id('30000000', 3);
    final rinaId = id('30000000', 4);
    final dewiId = id('30000000', 5);
    final budiQr = id('32000000', 1);
    final sitiQr = id('32000000', 2);
    final agusQr = id('32000000', 3);
    final rinaQr = id('32000000', 4);
    final dewiQr = id('32000000', 5);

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
      UserProfile(
        id: adminId,
        role: Role.admin,
        email: 'admin@siaga-sampah.id',
        password: 'admin',
        active: true,
        profileId: adminProfileId,
        name: 'Super Admin',
      ),
      UserProfile(
        id: leaderId,
        role: Role.leader,
        active: true,
        profileId: leaderProfileId,
        areaId: area3Id,
        loginQrId: leaderQr,
        name: 'Hendra Wijaya',
      ),
      UserProfile(
        id: collectorId,
        role: Role.collector,
        active: true,
        profileId: collectorProfileId,
        areaId: area3Id,
        loginQrId: collector3Qr,
        name: 'Andi Pratama',
      ),
      UserProfile(
        id: budiId,
        role: Role.resident,
        active: true,
        profileId: id('33000000', 1),
        areaId: area3Id,
        loginQrId: budiQr,
        name: 'Budi Santoso',
        address: 'Blok A2 No. 05',
        familyCount: 4,
      ),
      UserProfile(
        id: sitiId,
        role: Role.resident,
        active: true,
        profileId: id('33000000', 2),
        areaId: area3Id,
        loginQrId: sitiQr,
        name: 'Siti Aminah',
        address: 'Blok B1 No. 12',
        familyCount: 3,
      ),
      UserProfile(
        id: agusId,
        role: Role.resident,
        active: true,
        profileId: id('33000000', 3),
        areaId: area3Id,
        loginQrId: agusQr,
        name: 'Agus Wijaya',
        address: 'Blok C3 No. 08',
        familyCount: 5,
      ),
      UserProfile(
        id: rinaId,
        role: Role.resident,
        active: true,
        profileId: id('33000000', 4),
        areaId: area3Id,
        loginQrId: rinaQr,
        name: 'Rina Marlina',
        address: 'Blok A4 No. 02',
        familyCount: 2,
      ),
      UserProfile(
        id: dewiId,
        role: Role.resident,
        active: true,
        profileId: id('33000000', 5),
        areaId: area3Id,
        loginQrId: dewiQr,
        name: 'Dewi Lestari',
        address: 'Blok B2 No. 03',
        familyCount: 4,
      ),
    ];

    final pickupRequests = [
      PickupRequest(
        id: id('50000000', 1),
        areaId: area3Id,
        userId: budiId,
        userName: 'Budi Santoso',
        userAddress: 'Blok A2 No. 05',
        eventType: 'Pernikahan',
        pickupDate: today,
        status: PickupStatus.scheduled,
        createdAt: today.subtract(const Duration(days: 2)),
        reviewedBy: leaderId,
        reviewedAt: today.subtract(const Duration(days: 1)),
      ),
      PickupRequest(
        id: id('50000000', 2),
        areaId: area3Id,
        userId: sitiId,
        userName: 'Siti Aminah',
        userAddress: 'Blok B1 No. 12',
        eventType: 'Ulang tahun',
        pickupDate: today,
        status: PickupStatus.scheduled,
        createdAt: today.subtract(const Duration(days: 2)),
        reviewedBy: leaderId,
        reviewedAt: today.subtract(const Duration(days: 1)),
      ),
      PickupRequest(
        id: id('50000000', 3),
        areaId: area3Id,
        userId: agusId,
        userName: 'Agus Wijaya',
        userAddress: 'Blok C3 No. 08',
        eventType: 'Pengajian',
        pickupDate: today.add(const Duration(days: 1)),
        status: PickupStatus.submitted,
        createdAt: today.subtract(const Duration(days: 1)),
        notes: 'Mohon diambil pagi.',
      ),
      PickupRequest(
        id: id('50000000', 4),
        areaId: area3Id,
        userId: rinaId,
        userName: 'Rina Marlina',
        userAddress: 'Blok A4 No. 02',
        eventType: 'Syukuran',
        pickupDate: today.add(const Duration(days: 1)),
        status: PickupStatus.submitted,
        createdAt: today.subtract(const Duration(days: 1)),
      ),
      PickupRequest(
        id: id('50000000', 5),
        areaId: area3Id,
        userId: dewiId,
        userName: 'Dewi Lestari',
        userAddress: 'Blok B2 No. 03',
        eventType: 'Kerja Bakti',
        pickupDate: today.subtract(const Duration(days: 1)),
        status: PickupStatus.completed,
        createdAt: today.subtract(const Duration(days: 4)),
        reviewedBy: leaderId,
        reviewedAt: today.subtract(const Duration(days: 3)),
        completedBy: collectorId,
        completedAt: today.subtract(const Duration(days: 1)),
      ),
      PickupRequest(
        id: id('50000000', 6),
        areaId: area3Id,
        userId: budiId,
        userName: 'Budi Santoso',
        userAddress: 'Blok A2 No. 05',
        eventType: 'Rapat Warga',
        pickupDate: today.subtract(const Duration(days: 2)),
        status: PickupStatus.rejected,
        createdAt: today.subtract(const Duration(days: 5)),
        reviewedBy: leaderId,
        reviewedAt: today.subtract(const Duration(days: 3)),
        rejectionReason: 'Jadwal bentrok dengan pengangkutan rutin.',
      ),
    ];

    final collectionScans = [
      CollectionScan(
        id: id('60000000', 1),
        areaId: area3Id,
        userId: collectorId,
        startedAt: at(today, 7),
        startPhotoKey: 'arrival_today_1.jpg',
        completedAt: at(today, 8),
        completionPhotoKey: 'completion_today_1.jpg',
        estimatedVolume: EstimatedVolume.large,
        volumeLiters: EstimatedVolume.large.capacityLiters,
        dominantCategory: WasteCategory.organic,
        status: CollectionStatus.completed,
      ),
      CollectionScan(
        id: id('60000000', 2),
        areaId: area3Id,
        userId: collectorId,
        startedAt: at(today, 9),
        startPhotoKey: 'arrival_today_2.jpg',
        completedAt: at(today, 10),
        completionPhotoKey: 'completion_today_2.jpg',
        estimatedVolume: EstimatedVolume.medium,
        volumeLiters: EstimatedVolume.medium.capacityLiters,
        dominantCategory: WasteCategory.mixed,
        status: CollectionStatus.completed,
      ),
      CollectionScan(
        id: id('60000000', 3),
        areaId: area3Id,
        userId: collectorId,
        startedAt: at(lastMonth.start.add(const Duration(days: 14)), 8),
        startPhotoKey: 'arrival_last_month.jpg',
        completedAt: at(lastMonth.start.add(const Duration(days: 14)), 9),
        completionPhotoKey: 'completion_last_month.jpg',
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
        userId: budiId,
        userName: 'Budi Santoso',
        period: period,
        amount: monthlyDuesAmount,
        method: PaymentMethod.cash,
        status: PaymentStatus.paid,
        paidAt: at(today, 9),
        confirmedBy: leaderId,
        confirmedAt: at(today, 10),
      ),
      DuesPayment(
        id: id('40000000', 2),
        areaId: area3Id,
        userId: sitiId,
        userName: 'Siti Aminah',
        period: period,
        amount: monthlyDuesAmount,
        method: PaymentMethod.cash,
        status: PaymentStatus.pending,
        token: cashToken(period, 2),
        paidAt: at(today, 9, 20),
      ),
      DuesPayment(
        id: id('40000000', 3),
        areaId: area3Id,
        userId: agusId,
        userName: 'Agus Wijaya',
        period: period,
        amount: monthlyDuesAmount,
        method: PaymentMethod.cash,
        status: PaymentStatus.unpaid,
      ),
      DuesPayment(
        id: id('40000000', 4),
        areaId: area3Id,
        userId: rinaId,
        userName: 'Rina Marlina',
        period: period,
        amount: monthlyDuesAmount,
        method: PaymentMethod.cash,
        status: PaymentStatus.paid,
        paidAt: at(today, 11),
        confirmedBy: leaderId,
        confirmedAt: at(today, 12),
      ),
      DuesPayment(
        id: id('40000000', 5),
        areaId: area3Id,
        userId: dewiId,
        userName: 'Dewi Lestari',
        period: period,
        amount: monthlyDuesAmount,
        method: PaymentMethod.cash,
        status: PaymentStatus.unpaid,
      ),
      for (var index = 0; index < 5; index++)
        DuesPayment(
          id: id('40000000', 6 + index),
          areaId: area3Id,
          userId: users[3 + index].id,
          userName: users[3 + index].displayName,
          period: lastMonth,
          amount: monthlyDuesAmount,
          method: PaymentMethod.cash,
          status: PaymentStatus.paid,
          paidAt: at(lastMonth.start.add(const Duration(days: 4)), 9),
          confirmedBy: leaderId,
          confirmedAt: at(lastMonth.start.add(const Duration(days: 5)), 9),
        ),
    ];

    final cashHandovers = [
      CashHandover(
        id: id('70000000', 1),
        areaId: area3Id,
        giverId: leaderId,
        recipientId: collectorId,
        amount: 650000,
        proofPhotoKey: 'handover_waiting.jpg',
        status: HandoverStatus.waitingConfirmation,
        submittedAt: today.subtract(const Duration(days: 1)),
      ),
      CashHandover(
        id: id('70000000', 2),
        areaId: area3Id,
        giverId: leaderId,
        recipientId: collectorId,
        amount: 500000,
        proofPhotoKey: 'handover_confirmed.jpg',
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

  /// Resolves a role login QR (`leader:` / `collector:` / `resident:`).
  UserProfile? findUserByLoginQr(String qr, Role role) {
    for (final user in users) {
      if (user.role == role && user.loginQrId == qr) return user;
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
      if (payment.token == token.trim()) return payment;
    }
    return null;
  }
}
