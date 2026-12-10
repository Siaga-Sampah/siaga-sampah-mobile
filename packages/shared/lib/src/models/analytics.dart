import 'package:core/core.dart';
import 'package:flutter/foundation.dart';

/// One month of operational and financial data for charts.
final class MonthlyTrendPoint {
  const MonthlyTrendPoint({
    required this.period,
    required this.pickupCount,
    required this.volume,
    required this.duesCollected,
  });

  final MonthYear period;
  final int pickupCount;

  /// Cubic meters (m³).
  final double volume;
  final int duesCollected;

  @override
  bool operator ==(Object other) =>
      other is MonthlyTrendPoint &&
      other.period == period &&
      other.pickupCount == pickupCount &&
      other.volume == volume &&
      other.duesCollected == duesCollected;

  @override
  int get hashCode => Object.hash(period, pickupCount, volume, duesCollected);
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
    required this.volume,
  });

  final String areaId;
  final String rtLabel;
  final int residentCount;
  final int paidHouseholds;
  final int duesCollected;
  final int duesTarget;
  final int pickupCount;

  /// Cubic meters (m³).
  final double volume;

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
      other.volume == volume;

  @override
  int get hashCode => Object.hash(
    areaId,
    rtLabel,
    residentCount,
    paidHouseholds,
    duesCollected,
    duesTarget,
    pickupCount,
    volume,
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
    required this.totalVolume,
    required this.organicVolume,
    required this.inorganicVolume,
    required this.mixedVolume,
    required this.depositTotal,
    required this.trend,
    required this.areaBreakdown,
    this.predictedVolume,
  });

  final MonthYear period;
  final int residentCount;
  final int paidHouseholds;
  final int unpaidHouseholds;
  final int duesCollected;
  final int duesTarget;
  final int routinePickups;
  final int extraPickups;

  /// All volume values are cubic meters (m³).
  final double totalVolume;
  final double organicVolume;
  final double inorganicVolume;
  final double mixedVolume;
  final int depositTotal;
  final double? predictedVolume;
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
      other.totalVolume == totalVolume &&
      other.organicVolume == organicVolume &&
      other.inorganicVolume == inorganicVolume &&
      other.mixedVolume == mixedVolume &&
      other.depositTotal == depositTotal &&
      other.predictedVolume == predictedVolume &&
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
    totalVolume,
    organicVolume,
    inorganicVolume,
    mixedVolume,
    depositTotal,
    predictedVolume,
    Object.hashAll(trend),
    Object.hashAll(areaBreakdown),
  );
}
