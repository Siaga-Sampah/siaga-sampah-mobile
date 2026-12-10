import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../test_helpers.dart';

void main() {
  late MockDataSource data;
  late MockAnalyticsRepository analytics;

  setUp(() {
    data = createDataSource();
    analytics = MockAnalyticsRepository(data, zeroConfig);
  });

  group('MockAnalyticsRepository', () {
    final period = MonthYear.fromDate(testNow);

    test('builds the admin snapshot with per-area breakdown', () async {
      final snapshot = await analytics.getAdminAnalytics(period);

      expect(snapshot.residentCount, 5);
      expect(snapshot.paidHouseholds, 2);
      expect(snapshot.duesCollected, 50000);
      expect(snapshot.duesTarget, 5 * MockDataSource.monthlyDuesAmount);
      expect(snapshot.routinePickups, 2);
      // Two scheduled today + one completed yesterday, all in this month.
      expect(snapshot.extraPickups, 3);
      expect(snapshot.totalPickups, 5);
      expect(snapshot.totalVolume, closeTo(0.77, 0.0001));
      expect(snapshot.organicVolume, closeTo(0.45, 0.0001));
      expect(snapshot.mixedVolume, closeTo(0.32, 0.0001));
      expect(snapshot.inorganicVolume, 0);
      expect(snapshot.trend, hasLength(5));
      expect(snapshot.areaBreakdown, hasLength(3));
      expect(snapshot.predictedVolume, isNotNull);
    });

    test('builds leader and collector snapshots for one area', () async {
      final area = data.areas[2];

      final leader = await analytics.getLeaderAnalytics(area.id, period);
      final collector = await analytics.getCollectorAnalytics(area.id, period);

      expect(leader.residentCount, 5);
      expect(leader.paidHouseholds, 2);
      expect(leader.unpaidHouseholds, 3);
      expect(leader.areaBreakdown, isEmpty);
      expect(leader.depositTotal, 0); // confirmed handover is last month
      expect(collector.totalVolume, closeTo(0.77, 0.0001));
    });

    test('returns empty aggregates for a future period', () async {
      final next = period.next();

      final snapshot = await analytics.getLeaderAnalytics(
        data.areas[2].id,
        next,
      );

      expect(snapshot.duesCollected, 0);
      expect(snapshot.routinePickups, 0);
      expect(snapshot.extraPickups, 0);
      expect(snapshot.totalVolume, 0);
      expect(snapshot.trend, hasLength(5));
    });

    test('throws for an unknown area', () async {
      expect(
        () => analytics.getLeaderAnalytics('missing', period),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
