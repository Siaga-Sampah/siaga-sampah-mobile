import 'package:core/core.dart';

import '../models/area.dart';
import '../repositories/area_repository.dart';
import 'mock_behavior_config.dart';
import 'mock_data_source.dart';

/// Seeded Area management for the Administrator app.
final class MockAreaRepository implements AreaRepository {
  MockAreaRepository(this._dataSource, this._config);

  final MockDataSource _dataSource;
  final MockBehaviorConfig _config;

  @override
  Future<List<Area>> getAreas() async {
    await _config.simulate();
    final areas = [..._dataSource.areas]
      ..sort((a, b) => a.rtNo.compareTo(b.rtNo));
    return List.unmodifiable(areas);
  }

  @override
  Future<Area?> getAreaById(String id) async {
    await _config.simulate();
    return _dataSource.findAreaById(id);
  }

  @override
  Future<Area?> getAreaByAreaQr(String areaId) async {
    await _config.simulate();
    return _dataSource.findAreaByAreaQr(areaId);
  }

  @override
  Future<Area?> getAreaByCollectorQr(String collectorId) async {
    await _config.simulate();
    return _dataSource.findAreaByCollectorQr(collectorId);
  }

  @override
  Future<Area> createArea({
    required String rtNo,
    required String rwNo,
    required String kelurahan,
    required String kecamatan,
    required String city,
  }) async {
    await _config.simulate();
    _validateFields(
      rtNo: rtNo,
      rwNo: rwNo,
      kelurahan: kelurahan,
      kecamatan: kecamatan,
      city: city,
    );

    final area = Area(
      id: Uuid.v4(),
      rtNo: rtNo.trim(),
      rwNo: rwNo.trim(),
      kelurahan: kelurahan.trim(),
      kecamatan: kecamatan.trim(),
      city: city.trim(),
      areaId: Uuid.v4(),
      collectorIds: [Uuid.v4()],
    );
    _dataSource.areas.add(area);
    return area;
  }

  @override
  Future<Area> updateArea({
    required String id,
    String? rtNo,
    String? rwNo,
    String? kelurahan,
    String? kecamatan,
    String? city,
    bool? isActive,
  }) async {
    await _config.simulate();
    final existing = _dataSource.findAreaById(id);
    if (existing == null) {
      throw const NotFoundException('Area tidak ditemukan.');
    }
    final updated = existing.copyWith(
      rtNo: rtNo?.trim(),
      rwNo: rwNo?.trim(),
      kelurahan: kelurahan?.trim(),
      kecamatan: kecamatan?.trim(),
      city: city?.trim(),
      isActive: isActive,
    );
    _dataSource.areas[_dataSource.areas.indexOf(existing)] = updated;
    return updated;
  }

  @override
  Future<void> deleteArea(String id) async {
    await _config.simulate();
    final existing = _dataSource.findAreaById(id);
    if (existing == null) {
      throw const NotFoundException('Area tidak ditemukan.');
    }
    _dataSource.areas.remove(existing);
  }

  @override
  Future<Area> regenerateQrCodes(String id) async {
    await _config.simulate();
    final existing = _dataSource.findAreaById(id);
    if (existing == null) {
      throw const NotFoundException('Area tidak ditemukan.');
    }
    final updated = existing.copyWith(
      areaId: Uuid.v4(),
      collectorIds: [Uuid.v4()],
    );
    _dataSource.areas[_dataSource.areas.indexOf(existing)] = updated;
    return updated;
  }

  void _validateFields({
    required String rtNo,
    required String rwNo,
    required String kelurahan,
    required String kecamatan,
    required String city,
  }) {
    final errors = <String, String>{};
    void check(String field, String? value, String label) {
      final error = Validators.required(value, fieldName: label);
      if (error != null) errors[field] = error;
    }

    check('rtNo', rtNo, 'RT');
    check('rwNo', rwNo, 'RW');
    check('kelurahan', kelurahan, 'Kelurahan');
    check('kecamatan', kecamatan, 'Kecamatan');
    check('city', city, 'Kota');

    if (errors.isNotEmpty) {
      throw ValidationException('Lengkapi data area.', fieldErrors: errors);
    }
  }
}
