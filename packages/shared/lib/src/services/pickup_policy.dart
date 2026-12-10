import 'package:core/core.dart';

/// Business rules for additional/event pickup requests.
abstract final class PickupPolicy {
  static const int maxRequestsPerDay = 5;

  /// Validates the H-1 rule and the per-RT daily quota.
  static void validateSubmission({
    required DateTime pickupDate,
    required DateTime today,
    required int existingCount,
  }) {
    final dateError = Validators.pickupDate(pickupDate, today: today);
    if (dateError != null) {
      throw ValidationException(
        dateError,
        fieldErrors: {'pickupDate': dateError},
      );
    }

    final quotaError = Validators.pickupQuota(
      existingCount: existingCount,
      maxPerDay: maxRequestsPerDay,
    );
    if (quotaError != null) {
      throw QuotaExceededException(
        quotaError,
        limit: maxRequestsPerDay,
        used: existingCount,
      );
    }
  }
}
