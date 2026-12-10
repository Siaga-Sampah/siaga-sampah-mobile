import 'package:core/core.dart';

import '../models/enums.dart';
import '../models/user_profile.dart';
import '../repositories/resident_repository.dart';
import 'mock_behavior_config.dart';
import 'mock_data_source.dart';

/// Seeded resident onboarding and profile management for the Leader app.
final class MockResidentRepository implements ResidentRepository {
  MockResidentRepository(this._dataSource, this._config);

  final MockDataSource _dataSource;
  final MockBehaviorConfig _config;

  @override
  Future<List<UserProfile>> getResidents(String areaId) async {
    await _config.simulate();
    return List.unmodifiable(_dataSource.residentsIn(areaId));
  }

  @override
  Future<UserProfile?> getResidentById(String id) async {
    await _config.simulate();
    final user = _dataSource.findUserById(id);
    return user?.role == Role.resident ? user : null;
  }

  @override
  Future<UserProfile> createResident(String areaId) async {
    await _config.simulate();
    if (_dataSource.findAreaById(areaId) == null) {
      throw const NotFoundException('Area tidak ditemukan.');
    }
    final resident = UserProfile(
      id: Uuid.v4(),
      role: Role.resident,
      active: true,
      profileId: Uuid.v4(),
      areaId: areaId,
      loginQrId: Uuid.v4(),
      familyCount: 0,
    );
    _dataSource.users.add(resident);
    return resident;
  }

  @override
  Future<UserProfile> updateResident({
    required String id,
    String? name,
    String? address,
    int? familyCount,
    String? photoKey,
  }) async {
    await _config.simulate();
    final resident = _dataSource.findUserById(id);
    if (resident == null || resident.role != Role.resident) {
      throw const NotFoundException('Data warga tidak ditemukan.');
    }
    if (familyCount != null && familyCount < 1) {
      throw const ValidationException(
        'Jumlah keluarga minimal 1.',
        fieldErrors: {'familyCount': 'Jumlah keluarga minimal 1.'},
      );
    }
    final updated = resident.copyWith(
      name: name?.trim(),
      address: address?.trim(),
      familyCount: familyCount,
      photoKey: photoKey,
    );
    _dataSource.users[_dataSource.users.indexOf(resident)] = updated;
    if (_dataSource.currentUser?.id == id) {
      _dataSource.currentUser = updated;
    }
    return updated;
  }

  @override
  Future<void> deleteResident(String id) async {
    await _config.simulate();
    final resident = _dataSource.findUserById(id);
    if (resident == null || resident.role != Role.resident) {
      throw const NotFoundException('Data warga tidak ditemukan.');
    }
    _dataSource.users.remove(resident);
  }
}
