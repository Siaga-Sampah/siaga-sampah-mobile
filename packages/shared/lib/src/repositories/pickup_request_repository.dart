import '../models/enums.dart';
import '../models/pickup_request.dart';

/// Additional/event pickup requests and their approval workflow.
abstract interface class PickupRequestRepository {
  Future<List<PickupRequest>> getByArea(
    String areaId, {
    PickupStatus? status,
    DateTime? from,
    DateTime? to,
  });

  Future<List<PickupRequest>> getForResident(String userId);

  /// Today's approved (`scheduled`) requests for the Collector.
  Future<List<PickupRequest>> getTodayForCollector(String areaId);

  Future<int> countForDate(String areaId, DateTime date);

  /// Enforces the H-1 minimum date and 5-requests/day quota.
  Future<PickupRequest> submitRequest({
    required String userId,
    required String eventType,
    required DateTime pickupDate,
    String? notes,
  });

  /// Leader: `submitted` -> `scheduled`.
  Future<PickupRequest> approve(String id);

  /// Leader: `submitted` -> `rejected`.
  Future<PickupRequest> reject(String id, {String? reason});

  /// Collector: `scheduled` -> `completed` (no QR, no time field).
  Future<PickupRequest> complete(String id);
}
