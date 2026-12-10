import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../test_helpers.dart';

void main() {
  late MockDataSource data;
  late MockResidentRepository residents;

  setUp(() {
    data = createDataSource();
    residents = MockResidentRepository(data, zeroConfig);
  });

  group('MockResidentRepository', () {
    test('lists residents of an area sorted by name', () async {
      final area = data.areas[2];
      final result = await residents.getResidents(area.id);

      expect(result, hasLength(5));
      expect(result.first.displayName, 'Agus Wijaya');
      expect(result.every((user) => user.role == Role.resident), isTrue);
    });

    test('returns null when the user is not a resident', () async {
      final admin = data.findUserByRole(Role.admin)!;

      expect(await residents.getResidentById(admin.id), isNull);
    });

    test('creates a resident with a login QR', () async {
      final area = data.areas[2];
      final before = await residents.getResidents(area.id);

      final created = await residents.createResident(area.id);
      final after = await residents.getResidents(area.id);

      expect(Uuid.isValid(created.id), isTrue);
      expect(Uuid.isValid(created.profileId!), isTrue);
      expect(Uuid.isValid(created.loginQrId!), isTrue);
      expect(created.role, Role.resident);
      expect(created.areaId, area.id);
      expect(created.name, isNull);
      expect(created.address, isNull);
      expect(after.length, before.length + 1);
      expect(data.findUserByLoginQr(created.loginQrId!, Role.resident), created);
    });

    test('updates and deletes a resident', () async {
      final resident = data.residentsIn(data.areas[2].id).first;

      final updated = await residents.updateResident(
        id: resident.id,
        name: 'Agus Baru',
        address: 'Blok D1 No. 01',
        familyCount: 6,
      );
      expect(updated.name, 'Agus Baru');
      expect(updated.familyCount, 6);

      await residents.deleteResident(resident.id);
      expect(await residents.getResidentById(resident.id), isNull);
    });

    test('rejects invalid family counts', () async {
      final resident = data.residentsIn(data.areas[2].id).first;

      expect(
        () => residents.updateResident(id: resident.id, familyCount: 0),
        throwsA(isA<ValidationException>()),
      );
    });

    test('throws for unknown residents', () async {
      expect(
        () => residents.updateResident(id: 'missing', name: 'X'),
        throwsA(isA<NotFoundException>()),
      );
      expect(
        () => residents.deleteResident('missing'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
