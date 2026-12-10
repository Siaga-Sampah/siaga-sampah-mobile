import 'package:core/core.dart';

import '../models/analytics.dart';
import '../models/area.dart';
import '../models/collection_scan.dart';
import '../models/enums.dart';
import '../models/pickup_request.dart';
import '../repositories/analytics_repository.dart';
import 'mock_behavior_config.dart';
import 'mock_data_source.dart';

/// Aggregates the seeded store into role-specific analytics snapshots.
final class MockAnalyticsRepository implements AnalyticsRepository {
  MockAnalyticsRepository(this._dataSource, this._config);

  final MockDataSource _dataSource;
  final MockBehaviorConfig _config;

  @override
  Future<AnalyticsSnapshot> getAdminAnalytics(MonthYear period) async {
    await _config.simulate();
    return _snapshot(period: period, areaId: null, includeAreas: true);
  }

  @override
  Future<AnalyticsSnapshot> getLeaderAnalytics(
    String areaId,
    MonthYear period,
  ) async {
    await _config.simulate();
    return _snapshot(period: period, areaId: areaId, includeAreas: false);
  }

  @override
  Future<AnalyticsSnapshot> getCollectorAnalytics(
    String areaId,
    MonthYear period,
  ) async {
    await _config.simulate();
    return _snapshot(period: period, areaId: areaId, includeAreas: false);
  }

  AnalyticsSnapshot _snapshot({
    required MonthYear period,
    required String? areaId,
    required bool includeAreas,
  }) {
    final areas = areaId == null
        ? _dataSource.areas
        : _dataSource.areas.where((area) => area.id == areaId).toList();
    if (areaId != null && areas.isEmpty) {
      throw const NotFoundException('Area tidak ditemukan.');
    }

    final residents = areas
        .expand((area) => _dataSource.residentsIn(area.id))
        .toList();
    final payments = _dataSource.duesPayments
        .where(
          (payment) =>
              payment.period == period &&
              (areaId == null || payment.areaId == areaId),
        )
        .toList();
    final paidPayments = payments.where(
      (payment) => payment.status == PaymentStatus.paid,
    );
    final duesCollected = paidPayments.fold<int>(
      0,
      (sum, payment) => sum + payment.amount,
    );
    final paidHouseholds = paidPayments
        .map((payment) => payment.residentId)
        .toSet()
        .length;
    final residentCount = residents.length;
    final unpaidHouseholds = residentCount > paidHouseholds
        ? residentCount - paidHouseholds
        : 0;

    final scans = _scansFor(period, areaId);
    final extras = _extraPickupsFor(period, areaId);
    final volumeM3 = _volumeOf(scans);

    final handovers = _dataSource.cashHandovers.where(
      (handover) =>
          handover.status == HandoverStatus.confirmed &&
          period.contains(handover.submittedAt) &&
          (areaId == null || handover.areaId == areaId),
    );
    final depositTotal = handovers.fold<int>(
      0,
      (sum, handover) => sum + handover.nominal,
    );

    final trend = [
      for (var offset = 4; offset >= 0; offset--)
        _trendPoint(period.previous(offset), areaId),
    ];
    final nonZeroVolumes = trend
        .where((point) => point.volumeM3 > 0)
        .map((point) => point.volumeM3)
        .toList();
    final predictedVolumeM3 = nonZeroVolumes.isEmpty
        ? null
        : nonZeroVolumes.reduce((a, b) => a + b) / nonZeroVolumes.length;

    return AnalyticsSnapshot(
      period: period,
      residentCount: residentCount,
      paidHouseholds: paidHouseholds,
      unpaidHouseholds: unpaidHouseholds,
      duesCollected: duesCollected,
      duesTarget: residentCount * MockDataSource.monthlyDuesAmount,
      routinePickups: scans.length,
      extraPickups: extras.length,
      volumeM3: volumeM3,
      organicM3: _categoryVolume(scans, WasteCategory.organic),
      inorganicM3: _categoryVolume(scans, WasteCategory.inorganic),
      mixedM3: _categoryVolume(scans, WasteCategory.mixed),
      depositTotal: depositTotal,
      predictedVolumeM3: predictedVolumeM3,
      trend: List.unmodifiable(trend),
      areaBreakdown: List.unmodifiable(
        includeAreas
            ? areas.map((area) => _areaSummary(area, period)).toList()
            : const <AreaAnalyticsSummary>[],
      ),
    );
  }

  MonthlyTrendPoint _trendPoint(MonthYear period, String? areaId) {
    final scans = _scansFor(period, areaId);
    final extras = _extraPickupsFor(period, areaId);
    final dues = _dataSource.duesPayments
        .where(
          (payment) =>
              payment.period == period &&
              payment.status == PaymentStatus.paid &&
              (areaId == null || payment.areaId == areaId),
        )
        .fold<int>(0, (sum, payment) => sum + payment.amount);

    return MonthlyTrendPoint(
      period: period,
      pickupCount: scans.length + extras.length,
      volumeM3: _volumeOf(scans),
      duesCollected: dues,
    );
  }

  AreaAnalyticsSummary _areaSummary(Area area, MonthYear period) {
    final residents = _dataSource.residentsIn(area.id);
    final paid = _dataSource.duesPayments.where(
      (payment) =>
          payment.areaId == area.id &&
          payment.period == period &&
          payment.status == PaymentStatus.paid,
    );
    final scans = _scansFor(period, area.id);
    final extras = _extraPickupsFor(period, area.id);

    return AreaAnalyticsSummary(
      areaId: area.id,
      rtLabel: area.rtLabel,
      residentCount: residents.length,
      paidHouseholds: paid.map((payment) => payment.residentId).toSet().length,
      duesCollected: paid.fold<int>(0, (sum, payment) => sum + payment.amount),
      duesTarget: residents.length * MockDataSource.monthlyDuesAmount,
      pickupCount: scans.length + extras.length,
      volumeM3: _volumeOf(scans),
    );
  }

  List<CollectionScan> _scansFor(MonthYear period, String? areaId) {
    return _dataSource.collectionScans
        .where(
          (scan) =>
              scan.status == CollectionStatus.completed &&
              scan.completedAt != null &&
              period.contains(scan.completedAt!) &&
              (areaId == null || scan.areaId == areaId),
        )
        .toList();
  }

  List<PickupRequest> _extraPickupsFor(MonthYear period, String? areaId) {
    return _dataSource.pickupRequests
        .where(
          (request) =>
              period.contains(request.pickupDate) &&
              (request.status == PickupStatus.scheduled ||
                  request.status == PickupStatus.completed) &&
              (areaId == null || request.areaId == areaId),
        )
        .toList();
  }

  double _volumeOf(Iterable<CollectionScan> scans) {
    return scans.fold<double>(0, (sum, scan) {
      final liters =
          scan.volumeLiters ?? scan.estimatedVolume?.capacityLiters ?? 0;
      return sum + liters / 1000;
    });
  }

  double _categoryVolume(
    Iterable<CollectionScan> scans,
    WasteCategory category,
  ) {
    return _volumeOf(
      scans.where(
        (scan) => (scan.dominantCategory ?? WasteCategory.mixed) == category,
      ),
    );
  }
}
