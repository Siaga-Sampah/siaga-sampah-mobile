import '../models/cash_handover.dart';

/// Cash deposit handover from Leader (giver) to Collector (recipient).
abstract interface class CashHandoverRepository {
  Future<List<CashHandover>> getByArea(String areaId);

  Future<CashHandover?> getPendingForCollector(String areaId);

  Future<CashHandover> submitHandover({
    required String areaId,
    required String giverId,
    required String recipientId,
    required int amount,
    required String proofPhotoKey,
  });

  Future<CashHandover> confirmHandover(String id);
}
