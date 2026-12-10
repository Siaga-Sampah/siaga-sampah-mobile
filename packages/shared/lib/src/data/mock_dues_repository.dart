import 'package:core/core.dart';

import '../models/dues_payment.dart';
import '../models/enums.dart';
import '../repositories/dues_repository.dart';
import 'mock_behavior_config.dart';
import 'mock_data_source.dart';

/// Seeded dues workflow: resident cash -> Leader confirmation by token.
final class MockDuesRepository implements DuesRepository {
  MockDuesRepository(this._dataSource, this._config);

  final MockDataSource _dataSource;
  final MockBehaviorConfig _config;

  @override
  Future<List<DuesPayment>> getByArea(
    String areaId, {
    MonthYear? period,
    PaymentStatus? status,
  }) async {
    await _config.simulate();
    final payments =
        _dataSource.duesPayments
            .where((payment) => payment.areaId == areaId)
            .where((payment) => period == null || payment.period == period)
            .where((payment) => status == null || payment.status == status)
            .toList()
          ..sort((a, b) => a.userName.compareTo(b.userName));
    return List.unmodifiable(payments);
  }

  @override
  Future<List<DuesPayment>> getForResident(String userId) async {
    await _config.simulate();
    final payments =
        _dataSource.duesPayments
            .where((payment) => payment.userId == userId)
            .toList()
          ..sort((a, b) => b.period.compareTo(a.period));
    return List.unmodifiable(payments);
  }

  @override
  Future<List<DuesPayment>> getPending(String areaId) async {
    await _config.simulate();
    return List.unmodifiable(
      _dataSource.duesPayments.where(
        (payment) =>
            payment.areaId == areaId && payment.status == PaymentStatus.pending,
      ),
    );
  }

  @override
  Future<DuesPayment?> getByToken(String token) async {
    await _config.simulate();
    return _dataSource.findDuesByToken(token.trim());
  }

  @override
  Future<DuesPayment> submitCashPayment({
    required String userId,
    required MonthYear period,
    required int amount,
  }) async {
    await _config.simulate();
    if (amount <= 0) {
      throw const ValidationException(
        'Nominal harus lebih dari 0.',
        fieldErrors: {'amount': 'Nominal harus lebih dari 0.'},
      );
    }
    final resident = _dataSource.findUserById(userId);
    if (resident == null || resident.role != Role.resident) {
      throw const NotFoundException('Data warga tidak ditemukan.');
    }
    final areaId = resident.areaId;
    if (areaId == null) {
      throw const ValidationException('Warga belum terhubung ke area.');
    }

    final existing = _findPayment(userId, period);
    if (existing != null &&
        (existing.status == PaymentStatus.paid ||
            existing.status == PaymentStatus.pending)) {
      throw const ConflictException('Pembayaran periode ini sudah diproses.');
    }

    final token = MockDataSource.cashToken(period, _nextTokenSequence(period));
    final now = _dataSource.now;
    final payment = DuesPayment(
      id: existing?.id ?? Uuid.v4(),
      areaId: areaId,
      userId: userId,
      userName: resident.displayName,
      period: period,
      amount: amount,
      method: PaymentMethod.cash,
      status: PaymentStatus.pending,
      token: token,
      paidAt: now,
    );

    if (existing == null) {
      _dataSource.duesPayments.add(payment);
    } else {
      _dataSource.duesPayments[_dataSource.duesPayments.indexOf(existing)] =
          payment;
    }
    return payment;
  }

  @override
  Future<DuesPayment> confirmCashPayment(String paymentId) async {
    await _config.simulate();
    final payment = _find(paymentId);
    if (payment.status != PaymentStatus.pending) {
      throw const ConflictException('Pembayaran tidak menunggu konfirmasi.');
    }
    final now = _dataSource.now;
    final updated = payment.copyWith(
      status: PaymentStatus.paid,
      paidAt: payment.paidAt ?? now,
      confirmedBy: _actorId(Role.leader, payment.areaId),
      confirmedAt: now,
    );
    _dataSource.duesPayments[_dataSource.duesPayments.indexOf(payment)] =
        updated;
    return updated;
  }

  @override
  Future<DuesPayment> rejectCashPayment(
    String paymentId, {
    String? reason,
  }) async {
    await _config.simulate();
    final payment = _find(paymentId);
    if (payment.status != PaymentStatus.pending) {
      throw const ConflictException('Pembayaran tidak menunggu konfirmasi.');
    }
    final updated = payment.copyWith(
      status: PaymentStatus.rejected,
      confirmedBy: _actorId(Role.leader, payment.areaId),
      rejectionReason: (reason?.trim().isEmpty ?? true) ? null : reason!.trim(),
    );
    _dataSource.duesPayments[_dataSource.duesPayments.indexOf(payment)] =
        updated;
    return updated;
  }

  String? _actorId(Role role, String? areaId) {
    final current = _dataSource.currentUser;
    if (current != null && current.role == role) return current.id;
    return _dataSource.findUserByRole(role, areaId: areaId)?.id;
  }

  DuesPayment _find(String id) {
    for (final payment in _dataSource.duesPayments) {
      if (payment.id == id) return payment;
    }
    throw const NotFoundException('Pembayaran tidak ditemukan.');
  }

  DuesPayment? _findPayment(String userId, MonthYear period) {
    for (final payment in _dataSource.duesPayments) {
      if (payment.userId == userId && payment.period == period) {
        return payment;
      }
    }
    return null;
  }

  int _nextTokenSequence(MonthYear period) {
    final prefix = MockDataSource.cashToken(period, 0).split('-').take(2).join('-');
    var max = 0;
    for (final payment in _dataSource.duesPayments) {
      final token = payment.token;
      if (token == null || !token.startsWith('$prefix-')) continue;
      final sequence = int.tryParse(token.substring(prefix.length + 1)) ?? 0;
      if (sequence > max) max = sequence;
    }
    return max + 1;
  }
}
