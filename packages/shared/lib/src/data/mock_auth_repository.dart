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
    required String identifier,
    required String password,
  }) async {
    await _config.simulate();
    final normalized = identifier.trim();
    if (normalized.isEmpty || password.isEmpty) {
      throw const ValidationException('Email/phone dan password wajib diisi.');
    }

    for (final user in _dataSource.users) {
      if (user.role != Role.admin) continue;
      final matches =
          user.email == normalized || user.phone == normalized;
      if (!matches || user.password != password) continue;
      if (!user.active) {
        throw const AuthException('Akun tidak aktif.');
      }
      _dataSource.currentUser = user;
      return user;
    }
    throw const AuthException('Email/telepon atau password salah.');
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

    if (role == Role.admin) {
      throw const AuthException(
        'Administrator masuk dengan email/telepon dan password.',
      );
    }

    final expected = switch (role) {
      Role.leader => QrPayloadType.leader,
      Role.collector => QrPayloadType.collector,
      Role.resident => QrPayloadType.resident,
      Role.admin => throw const AuthException('Role tidak didukung.'),
    };
    if (payload.type != expected) {
      throw AuthException('QR bukan login QR ${role.wireValue}.');
    }

    final user = _dataSource.findUserByLoginQr(payload.id, role);
    if (user == null) {
      throw const NotFoundException('QR pengguna tidak dikenali.');
    }
    if (!user.active) {
      throw const AuthException('Akun tidak aktif.');
    }
    _dataSource.currentUser = user;
    return user;
  }

  @override
  Future<UserProfile> updateProfile({
    required String userId,
    String? name,
    String? address,
    int? familyCount,
    String? photoKey,
  }) async {
    await _config.simulate();
    final user = _dataSource.findUserById(userId);
    if (user == null) {
      throw const NotFoundException('Pengguna tidak ditemukan.');
    }
    final updated = user.copyWith(
      name: name,
      address: address,
      familyCount: familyCount,
      photoKey: photoKey,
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
