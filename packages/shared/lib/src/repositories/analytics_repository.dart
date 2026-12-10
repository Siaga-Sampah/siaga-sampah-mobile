import 'package:core/core.dart';

import '../models/analytics.dart';

/// Aggregated operational and financial analytics per role.
abstract interface class AnalyticsRepository {
  Future<AnalyticsSnapshot> getAdminAnalytics(MonthYear period);

  Future<AnalyticsSnapshot> getLeaderAnalytics(String areaId, MonthYear period);

  Future<AnalyticsSnapshot> getCollectorAnalytics(
    String areaId,
    MonthYear period,
  );
}
