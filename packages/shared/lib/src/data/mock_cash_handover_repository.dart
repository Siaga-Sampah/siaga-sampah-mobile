import 'package:core/core.dart';

import '../models/cash_handover.dart';
import '../models/enums.dart';
import '../repositories/cash_handover_repository.dart';
import 'mock_behavior_config.dart';
import 'mock_data_source.dart';

/// Seeded Leader -> Collector cash handover workflow.
final class MockCashHandoverRepository implements CashHandoverRepository {
  MockCashHandoverRepository(this._dataSource, this._config);

  final MockDataSource _dataSource;
  final MockBehaviorConfig _config;

  @override
  Future<List<CashHandover>> getByArea(String areaId) async {
    await _config.simulate();
    final handovers =
        _dataSource.cashHandovers
            .where((handover) => handover.areaId == areaId)
            .toList()
          ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return List.unmodifiable(handovers);
  }

  @override
  Future<CashHandover?> getPendingForCollector(String areaId) async {
    await _config.simulate();
    for (final handover in _dataSource.cashHandovers) {
      if (handover.areaId == areaId &&
          handover.status == HandoverStatus.waitingConfirmation) {
        return handover;
      }
    }
    return null;
  }

  @override
  Future<CashHandover> submitHandover({
    required String areaId,
    required String leaderId,
    required String collectorId,
    required int nominal,
    required String proofPhotoPath,
  }) async {
    await _config.simulate();
    if (nominal <= 0) {
      throw const ValidationException(
        'Nominal harus lebih dari 0.',
        fieldErrors: {'nominal': 'Nominal harus lebih dari 0.'},
      );
    }
    if (proofPhotoPath.trim().isEmpty) {
      throw const ValidationException(
        'Foto bukti wajib dilampirkan.',
        fieldErrors: {'proofPhotoPath': 'Foto bukti wajib dilampirkan.'},
      );
    }
    if (_dataSource.findAreaById(areaId) == null) {
      throw const NotFoundException('Area tidak ditemukan.');
    }
    final leader = _dataSource.findUserById(leaderId);
    if (leader == null || leader.role != Role.leader) {
      throw const NotFoundException('Akun Ketua RT tidak ditemukan.');
    }
    final collector = _dataSource.findUserById(collectorId);
    if (collector == null || collector.role != Role.collector) {
      throw const NotFoundException('Akun Petugas tidak ditemukan.');
    }

    final handover = CashHandover(
      id: Uuid.v4(),
      areaId: areaId,
      leaderId: leaderId,
      collectorId: collectorId,
      nominal: nominal,
      proofPhotoPath: proofPhotoPath,
      status: HandoverStatus.waitingConfirmation,
      submittedAt: _dataSource.now,
    );
    _dataSource.cashHandovers.add(handover);
    return handover;
  }

  @override
  Future<CashHandover> confirmHandover(String id) async {
    await _config.simulate();
    CashHandover? existing;
    for (final handover in _dataSource.cashHandovers) {
      if (handover.id == id) existing = handover;
    }
    if (existing == null) {
      throw const NotFoundException('Setoran tidak ditemukan.');
    }
    if (existing.status != HandoverStatus.waitingConfirmation) {
      throw const ConflictException('Setoran sudah dikonfirmasi.');
    }
    final updated = existing.copyWith(
      status: HandoverStatus.confirmed,
      confirmedAt: _dataSource.now,
    );
    _dataSource.cashHandovers[_dataSource.cashHandovers.indexOf(existing)] =
        updated;
    return updated;
  }
}
