import '../models/area.dart';

/// Area (RT) management used by the Administrator app.
abstract interface class AreaRepository {
  Future<List<Area>> getAreas();

  Future<Area?> getAreaById(String id);

  Future<Area?> getAreaByAreaQr(String areaId);

  Future<Area?> getAreaByCollectorQr(String collectorId);

  Future<Area> createArea({
    required String rtNo,
    required String rwNo,
    required String kelurahan,
    required String kecamatan,
    required String city,
  });

  Future<Area> updateArea({
    required String id,
    String? rtNo,
    String? rwNo,
    String? kelurahan,
    String? kecamatan,
    String? city,
    bool? isActive,
  });

  Future<void> deleteArea(String id);

  Future<Area> regenerateQrCodes(String id);
}
