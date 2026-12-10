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
  Future<String> generateResidentQr(String areaId) async {
    await _config.simulate();
    if (_dataSource.findAreaById(areaId) == null) {
      throw const NotFoundException('Area tidak ditemukan.');
    }
    final qr = Uuid.v4();
    _dataSource.unassignedResidentQrCodes[qr] = areaId;
    return qr;
  }

  @override
  Future<List<String>> getUnassignedResidentQrCodes(String areaId) async {
    await _config.simulate();
    return List.unmodifiable(
      _dataSource.unassignedResidentQrCodes.entries
          .where((entry) => entry.value == areaId)
          .map((entry) => entry.key),
    );
  }

  @override
  Future<UserProfile> updateResident({
    required String id,
    String? name,
    String? blockAddress,
    int? familyCount,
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
      blockAddress: blockAddress?.trim(),
      familyCount: familyCount,
    );
    _dataSource.users[_dataSource.users.indexOf(resident)] = updated;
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
