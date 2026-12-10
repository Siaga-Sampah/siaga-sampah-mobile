import 'package:core/core.dart';

import '../models/enums.dart';
import '../models/pickup_request.dart';
import '../repositories/pickup_request_repository.dart';
import '../services/pickup_policy.dart';
import 'mock_behavior_config.dart';
import 'mock_data_source.dart';

/// Seeded pickup request workflow with H-1, quota, and day filtering.
final class MockPickupRequestRepository implements PickupRequestRepository {
  MockPickupRequestRepository(this._dataSource, this._config);

  final MockDataSource _dataSource;
  final MockBehaviorConfig _config;

  @override
  Future<List<PickupRequest>> getByArea(
    String areaId, {
    PickupStatus? status,
    DateTime? from,
    DateTime? to,
  }) async {
    await _config.simulate();
    final requests =
        _dataSource.pickupRequests
            .where((request) => request.areaId == areaId)
            .where((request) => status == null || request.status == status)
            .where((request) => _isWithin(request.pickupDate, from, to))
            .toList()
          ..sort((a, b) => a.pickupDate.compareTo(b.pickupDate));
    return List.unmodifiable(requests);
  }

  @override
  Future<List<PickupRequest>> getForResident(String userId) async {
    await _config.simulate();
    final requests =
        _dataSource.pickupRequests
            .where((request) => request.userId == userId)
            .toList()
          ..sort((a, b) => b.pickupDate.compareTo(a.pickupDate));
    return List.unmodifiable(requests);
  }

  @override
  Future<List<PickupRequest>> getTodayForCollector(String areaId) async {
    await _config.simulate();
    final today = _today;
    final requests =
        _dataSource.pickupRequests
            .where(
              (request) =>
                  request.areaId == areaId &&
                  request.status == PickupStatus.scheduled &&
                  _isSameDate(request.pickupDate, today),
            )
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return List.unmodifiable(requests);
  }

  @override
  Future<int> countForDate(String areaId, DateTime date) async {
    await _config.simulate();
    return _countForDate(areaId, date);
  }

  @override
  Future<PickupRequest> submitRequest({
    required String userId,
    required String eventType,
    required DateTime pickupDate,
    String? notes,
  }) async {
    await _config.simulate();
    final resident = _dataSource.findUserById(userId);
    if (resident == null || resident.role != Role.resident) {
      throw const NotFoundException('Data warga tidak ditemukan.');
    }
    final areaId = resident.areaId;
    if (areaId == null) {
      throw const ValidationException('Warga belum terhubung ke area.');
    }
    final errors = <String, String>{};
    if (eventType.trim().isEmpty) {
      errors['eventType'] = 'Jenis acara wajib diisi.';
    }
    if (errors.isNotEmpty) {
      throw ValidationException('Lengkapi data pengajuan.', fieldErrors: errors);
    }

    PickupPolicy.validateSubmission(
      pickupDate: pickupDate,
      today: _dataSource.now,
      existingCount: _countForDate(areaId, pickupDate),
    );

    final request = PickupRequest(
      id: Uuid.v4(),
      areaId: areaId,
      userId: resident.id,
      userName: resident.displayName,
      userAddress: resident.address ?? '-',
      eventType: eventType.trim(),
      pickupDate: DateTime(pickupDate.year, pickupDate.month, pickupDate.day),
      notes: (notes?.trim().isEmpty ?? true) ? null : notes!.trim(),
      status: PickupStatus.submitted,
      createdAt: _dataSource.now,
    );
    _dataSource.pickupRequests.add(request);
    return request;
  }

  @override
  Future<PickupRequest> approve(String id) async {
    await _config.simulate();
    final request = _find(id);
    if (request.status != PickupStatus.submitted) {
      throw const ConflictException('Pengajuan tidak dapat diterima.');
    }
    final reviewerId = _actorId(Role.leader, request.areaId);
    final updated = request.copyWith(
      status: PickupStatus.scheduled,
      reviewedBy: reviewerId,
      reviewedAt: _dataSource.now,
    );
    _replace(request, updated);
    return updated;
  }

  @override
  Future<PickupRequest> reject(String id, {String? reason}) async {
    await _config.simulate();
    final request = _find(id);
    if (request.status == PickupStatus.completed) {
      throw const ConflictException('Pengajuan sudah selesai.');
    }
    final reviewerId = _actorId(Role.leader, request.areaId);
    final updated = request.copyWith(
      status: PickupStatus.rejected,
      reviewedBy: reviewerId,
      reviewedAt: _dataSource.now,
      rejectionReason: (reason?.trim().isEmpty ?? true) ? null : reason!.trim(),
    );
    _replace(request, updated);
    return updated;
  }

  @override
  Future<PickupRequest> complete(String id) async {
    await _config.simulate();
    final request = _find(id);
    if (request.status != PickupStatus.scheduled) {
      throw const ConflictException('Hanya tugas terjadwal yang dapat diselesaikan.');
    }
    final collectorId = _actorId(Role.collector, request.areaId);
    final updated = request.copyWith(
      status: PickupStatus.completed,
      completedBy: collectorId,
      completedAt: _dataSource.now,
    );
    _replace(request, updated);
    return updated;
  }

  DateTime get _today {
    final now = _dataSource.now;
    return DateTime(now.year, now.month, now.day);
  }

  String? _actorId(Role role, String? areaId) {
    final current = _dataSource.currentUser;
    if (current != null && current.role == role) return current.id;
    return _dataSource.findUserByRole(role, areaId: areaId)?.id;
  }

  int _countForDate(String areaId, DateTime date) {
    // Counts every request for the date, including rejected ones, so the
    // 5/day cap is a hard limit.
    return _dataSource.pickupRequests
        .where(
          (request) =>
              request.areaId == areaId && _isSameDate(request.pickupDate, date),
        )
        .length;
  }

  PickupRequest _find(String id) {
    for (final request in _dataSource.pickupRequests) {
      if (request.id == id) return request;
    }
    throw const NotFoundException('Pengajuan tidak ditemukan.');
  }

  void _replace(PickupRequest oldValue, PickupRequest newValue) {
    _dataSource.pickupRequests[_dataSource.pickupRequests.indexOf(oldValue)] =
        newValue;
  }

  bool _isWithin(DateTime date, DateTime? from, DateTime? to) {
    if (from != null &&
        date.isBefore(DateTime(from.year, from.month, from.day))) {
      return false;
    }
    if (to != null && date.isAfter(DateTime(to.year, to.month, to.day))) {
      return false;
    }
    return true;
  }

  bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
