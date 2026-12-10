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

  Future<List<PickupRequest>> getForResident(String residentId);

  /// Today's approved (`scheduled`) requests for the Collector.
  Future<List<PickupRequest>> getTodayForCollector(String areaId);

  Future<int> countForDate(String areaId, DateTime date);

  /// Enforces the H-1 minimum date and 5-requests/day quota.
  Future<PickupRequest> submitRequest({
    required String residentId,
    required String eventType,
    required DateTime pickupDate,
    required String pickupTime,
    String? notes,
  });

  Future<PickupRequest> approve(String id);

  Future<PickupRequest> reject(String id, {String? reason});

  Future<PickupRequest> cancelByCollector(String id, {required String reason});
}
