import 'package:core/core.dart';

import '../models/enums.dart';
import '../models/user_profile.dart';
import '../repositories/auth_repository.dart';
import 'mock_behavior_config.dart';
import 'mock_data_source.dart';

/// Seeded authentication used by all four apps in the MVP.
final class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._dataSource, this._config);

  final MockDataSource _dataSource;
  final MockBehaviorConfig _config;

  @override
  Future<UserProfile> loginAdmin({
    required String username,
    required String password,
  }) async {
    await _config.simulate();
    final normalized = username.trim();
    if (normalized.isEmpty || password.isEmpty) {
      throw const ValidationException('Username dan password wajib diisi.');
    }
    if (normalized != 'admin' || password != 'admin') {
      throw const AuthException('Username atau password salah.');
    }
    final admin = _dataSource.findUserByRole(Role.admin);
    if (admin == null) {
      throw const NotFoundException('Akun administrator tidak ditemukan.');
    }
    _dataSource.currentUser = admin;
    return admin;
  }

  @override
  Future<UserProfile> loginWithQr({
    required String rawQr,
    required Role role,
  }) async {
    await _config.simulate();
    final payload = QrPayload.tryParse(rawQr);
    if (payload == null) {
      throw const ValidationException('Kode QR tidak valid.');
    }

    switch (role) {
      case Role.admin:
        throw const AuthException(
          'Administrator masuk dengan username dan password.',
        );

      case Role.leader:
        if (payload.type != QrPayloadType.area) {
          throw const AuthException('QR bukan AreaID Ketua RT.');
        }
        final area = _dataSource.findAreaByAreaQr(payload.id);
        if (area == null) {
          throw const NotFoundException('Area tidak ditemukan.');
        }
        final leader = _dataSource.findUserByRole(Role.leader, areaId: area.id);
        if (leader == null) {
          throw const NotFoundException('Akun Ketua RT tidak ditemukan.');
        }
        _dataSource.currentUser = leader;
        return leader;

      case Role.collector:
        if (payload.type != QrPayloadType.collector) {
          throw const AuthException('QR bukan CollectorID Petugas.');
        }
        final area = _dataSource.findAreaByCollectorQr(payload.id);
        if (area == null) {
          throw const NotFoundException('Area petugas tidak ditemukan.');
        }
        final collector = _dataSource.findUserByRole(
          Role.collector,
          areaId: area.id,
        );
        if (collector == null) {
          throw const NotFoundException('Akun Petugas tidak ditemukan.');
        }
        _dataSource.currentUser = collector;
        return collector;

      case Role.resident:
        if (payload.type != QrPayloadType.resident) {
          throw const AuthException('QR bukan ResidentID Warga.');
        }
        var resident = _dataSource.findUserById(payload.id);
        if (resident == null) {
          final areaId = _dataSource.unassignedResidentQrCodes[payload.id];
          if (areaId == null) {
            throw const NotFoundException('QR warga tidak dikenali.');
          }
          resident = UserProfile(
            id: payload.id,
            role: Role.resident,
            areaId: areaId,
          );
          _dataSource.users.add(resident);
          _dataSource.unassignedResidentQrCodes.remove(payload.id);
        }
        _dataSource.currentUser = resident;
        return resident;
    }
  }

  @override
  Future<UserProfile> updateProfile({
    required String userId,
    String? name,
    String? blockAddress,
    int? familyCount,
  }) async {
    await _config.simulate();
    final user = _dataSource.findUserById(userId);
    if (user == null) {
      throw const NotFoundException('Pengguna tidak ditemukan.');
    }
    final updated = user.copyWith(
      name: name,
      blockAddress: blockAddress,
      familyCount: familyCount,
    );
    final index = _dataSource.users.indexOf(user);
    _dataSource.users[index] = updated;
    if (_dataSource.currentUser?.id == userId) {
      _dataSource.currentUser = updated;
    }
    return updated;
  }

  @override
  Future<UserProfile?> currentUser() async {
    await _config.simulate();
    return _dataSource.currentUser;
  }

  @override
  Future<void> logout() async {
    await _config.simulate();
    _dataSource.currentUser = null;
  }
}
