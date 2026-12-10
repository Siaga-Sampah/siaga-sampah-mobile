import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../test_helpers.dart';

void main() {
  late MockDataSource data;
  late MockAreaRepository areas;

  setUp(() {
    data = createDataSource();
    areas = MockAreaRepository(data, zeroConfig);
  });

  group('MockAreaRepository', () {
    test('returns areas sorted by RT number', () async {
      final result = await areas.getAreas();

      expect(result.map((area) => area.rtNo), ['01', '02', '03']);
    });

    test('creates an area with generated UUID QR codes', () async {
      final area = await areas.createArea(
        rtNo: ' 04 ',
        rwNo: '02',
        kelurahan: 'Melati',
        kecamatan: 'Sukamaju',
        city: 'Kota Bekasi',
      );

      expect(area.rtNo, '04');
      expect(Uuid.isValid(area.areaId), isTrue);
      expect(area.collectorIds, hasLength(1));
      expect(Uuid.isValid(area.collectorIds.first), isTrue);
      expect(data.areas.contains(area), isTrue);
    });

    test('validates required area fields', () async {
      expect(
        () => areas.createArea(
          rtNo: ' ',
          rwNo: '',
          kelurahan: 'Melati',
          kecamatan: 'Sukamaju',
          city: 'Kota Bekasi',
        ),
        throwsA(
          isA<ValidationException>().having(
            (error) => error.fieldErrors.keys,
            'fields',
            containsAll(['rtNo', 'rwNo']),
          ),
        ),
      );
    });

    test('updates, regenerates, and deletes an area', () async {
      final area = data.areas.first;

      final updated = await areas.updateArea(id: area.id, rtNo: '11');
      expect(updated.rtNo, '11');

      final regenerated = await areas.regenerateQrCodes(area.id);
      expect(regenerated.areaId, isNot(area.areaId));
      expect(regenerated.collectorIds.first, isNot(area.collectorIds.first));

      await areas.deleteArea(area.id);
      expect(await areas.getAreaById(area.id), isNull);
    });

    test('looks up areas by AreaID and CollectorID', () async {
      final area = data.areas[1];

      expect(await areas.getAreaByAreaQr(area.areaId), area);
      expect(await areas.getAreaByCollectorQr(area.collectorIds.first), area);
      expect(await areas.getAreaByAreaQr('missing'), isNull);
    });

    test('throws for missing areas on update and delete', () async {
      expect(
        () => areas.updateArea(id: 'missing', rtNo: '01'),
        throwsA(isA<NotFoundException>()),
      );
      expect(
        () => areas.deleteArea('missing'),
        throwsA(isA<NotFoundException>()),
      );
      expect(
        () => areas.regenerateQrCodes('missing'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
