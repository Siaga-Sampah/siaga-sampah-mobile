import '../models/cash_handover.dart';

/// Cash deposit handover from Leader to Collector.
abstract interface class CashHandoverRepository {
  Future<List<CashHandover>> getByArea(String areaId);

  Future<CashHandover?> getPendingForCollector(String areaId);

  Future<CashHandover> submitHandover({
    required String areaId,
    required String leaderId,
    required String collectorId,
    required int nominal,
    required String proofPhotoPath,
  });

  Future<CashHandover> confirmHandover(String id);
}
