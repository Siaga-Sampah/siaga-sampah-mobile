import 'package:core/core.dart';
import 'package:flutter/foundation.dart';

/// One month of operational and financial data for charts.
final class MonthlyTrendPoint {
  const MonthlyTrendPoint({
    required this.period,
    required this.pickupCount,
    required this.volumeM3,
    required this.duesCollected,
  });

  final MonthYear period;
  final int pickupCount;
  final double volumeM3;
  final int duesCollected;

  @override
  bool operator ==(Object other) =>
      other is MonthlyTrendPoint &&
      other.period == period &&
      other.pickupCount == pickupCount &&
      other.volumeM3 == volumeM3 &&
      other.duesCollected == duesCollected;

  @override
  int get hashCode => Object.hash(period, pickupCount, volumeM3, duesCollected);
}

/// Per-area row used by the Administrator analytic screen.
final class AreaAnalyticsSummary {
  const AreaAnalyticsSummary({
    required this.areaId,
    required this.rtLabel,
    required this.residentCount,
    required this.paidHouseholds,
    required this.duesCollected,
    required this.duesTarget,
    required this.pickupCount,
    required this.volumeM3,
  });

  final String areaId;
  final String rtLabel;
  final int residentCount;
  final int paidHouseholds;
  final int duesCollected;
  final int duesTarget;
  final int pickupCount;
  final double volumeM3;

  double get duesProgress => duesTarget == 0 ? 0 : duesCollected / duesTarget;

  @override
  bool operator ==(Object other) =>
      other is AreaAnalyticsSummary &&
      other.areaId == areaId &&
      other.rtLabel == rtLabel &&
      other.residentCount == residentCount &&
      other.paidHouseholds == paidHouseholds &&
      other.duesCollected == duesCollected &&
      other.duesTarget == duesTarget &&
      other.pickupCount == pickupCount &&
      other.volumeM3 == volumeM3;

  @override
  int get hashCode => Object.hash(
    areaId,
    rtLabel,
    residentCount,
    paidHouseholds,
    duesCollected,
    duesTarget,
    pickupCount,
    volumeM3,
  );
}

/// Unified analytic snapshot returned for Admin, Leader, or Collector.
final class AnalyticsSnapshot {
  const AnalyticsSnapshot({
    required this.period,
    required this.residentCount,
    required this.paidHouseholds,
    required this.unpaidHouseholds,
    required this.duesCollected,
    required this.duesTarget,
    required this.routinePickups,
    required this.extraPickups,
    required this.volumeM3,
    required this.organicM3,
    required this.inorganicM3,
    required this.mixedM3,
    required this.depositTotal,
    required this.trend,
    required this.areaBreakdown,
    this.predictedVolumeM3,
  });

  final MonthYear period;
  final int residentCount;
  final int paidHouseholds;
  final int unpaidHouseholds;
  final int duesCollected;
  final int duesTarget;
  final int routinePickups;
  final int extraPickups;
  final double volumeM3;
  final double organicM3;
  final double inorganicM3;
  final double mixedM3;
  final int depositTotal;
  final double? predictedVolumeM3;
  final List<MonthlyTrendPoint> trend;
  final List<AreaAnalyticsSummary> areaBreakdown;

  int get totalPickups => routinePickups + extraPickups;

  double get duesProgress => duesTarget == 0 ? 0 : duesCollected / duesTarget;

  @override
  bool operator ==(Object other) =>
      other is AnalyticsSnapshot &&
      other.period == period &&
      other.residentCount == residentCount &&
      other.paidHouseholds == paidHouseholds &&
      other.unpaidHouseholds == unpaidHouseholds &&
      other.duesCollected == duesCollected &&
      other.duesTarget == duesTarget &&
      other.routinePickups == routinePickups &&
      other.extraPickups == extraPickups &&
      other.volumeM3 == volumeM3 &&
      other.organicM3 == organicM3 &&
      other.inorganicM3 == inorganicM3 &&
      other.mixedM3 == mixedM3 &&
      other.depositTotal == depositTotal &&
      other.predictedVolumeM3 == predictedVolumeM3 &&
      listEquals(other.trend, trend) &&
      listEquals(other.areaBreakdown, areaBreakdown);

  @override
  int get hashCode => Object.hash(
    period,
    residentCount,
    paidHouseholds,
    unpaidHouseholds,
    duesCollected,
    duesTarget,
    routinePickups,
    extraPickups,
    volumeM3,
    organicM3,
    inorganicM3,
    mixedM3,
    depositTotal,
    predictedVolumeM3,
    Object.hashAll(trend),
    Object.hashAll(areaBreakdown),
  );
}
