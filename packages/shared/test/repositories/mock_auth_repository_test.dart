import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../test_helpers.dart';

void main() {
  late MockDataSource data;
  late MockAuthRepository auth;

  setUp(() {
    data = createDataSource();
    auth = MockAuthRepository(data, zeroConfig);
  });

  group('MockAuthRepository', () {
    test('logs in the administrator with the MVP credentials', () async {
      final user = await auth.loginAdmin(username: 'admin', password: 'admin');

      expect(user.role, Role.admin);
      expect(await auth.currentUser(), user);
      expect(data.currentUser, user);
    });

    test('rejects wrong credentials and empty fields', () async {
      expect(
        () => auth.loginAdmin(username: 'admin', password: 'wrong'),
        throwsA(isA<AuthException>()),
      );
      expect(
        () => auth.loginAdmin(username: ' ', password: ''),
        throwsA(isA<ValidationException>()),
      );
    });

    test('logs in the Leader by scanning AreaID', () async {
      final area = data.areas[2];
      final rawQr = QrPayload(
        type: QrPayloadType.area,
        id: area.areaId,
      ).encode();

      final user = await auth.loginWithQr(rawQr: rawQr, role: Role.leader);

      expect(user.role, Role.leader);
      expect(user.areaId, area.id);
    });

    test('logs in the Collector by scanning CollectorID', () async {
      final area = data.areas[2];
      final rawQr = QrPayload(
        type: QrPayloadType.collector,
        id: area.collectorIds.first,
      ).encode();

      final user = await auth.loginWithQr(rawQr: rawQr, role: Role.collector);

      expect(user.role, Role.collector);
      expect(user.areaId, area.id);
    });

    test('logs in an existing Resident by scanning ResidentID', () async {
      final area = data.areas[2];
      final resident = data.residentsIn(area.id).first;
      final rawQr = QrPayload(
        type: QrPayloadType.resident,
        id: resident.id,
      ).encode();

      final user = await auth.loginWithQr(rawQr: rawQr, role: Role.resident);

      expect(user.id, resident.id);
      expect(user.isProfileComplete, isTrue);
    });

    test(
      'creates an incomplete profile for an unassigned ResidentID',
      () async {
        final qr = data.unassignedResidentQrCodes.keys.first;
        final rawQr = QrPayload(type: QrPayloadType.resident, id: qr).encode();

        final user = await auth.loginWithQr(rawQr: rawQr, role: Role.resident);

        expect(user.name, isNull);
        expect(user.blockAddress, isNull);
        expect(user.areaId, isNotNull);
        expect(data.unassignedResidentQrCodes.containsKey(qr), isFalse);
        expect(data.users.contains(user), isTrue);
      },
    );

    test('rejects malformed QR and mismatched payload types', () async {
      expect(
        () => auth.loginWithQr(rawQr: 'not-a-qr', role: Role.leader),
        throwsA(isA<ValidationException>()),
      );

      final area = data.areas[2];
      final areaQr = QrPayload(
        type: QrPayloadType.area,
        id: area.areaId,
      ).encode();
      expect(
        () => auth.loginWithQr(rawQr: areaQr, role: Role.collector),
        throwsA(isA<AuthException>()),
      );
      expect(
        () => auth.loginWithQr(rawQr: areaQr, role: Role.admin),
        throwsA(isA<AuthException>()),
      );
    });

    test('updates the profile and clears it on logout', () async {
      final user = await auth.loginAdmin(username: 'admin', password: 'admin');

      final updated = await auth.updateProfile(
        userId: user.id,
        name: 'Admin Baru',
        familyCount: 2,
      );
      expect(updated.name, 'Admin Baru');
      expect(updated.familyCount, 2);

      await auth.logout();
      expect(await auth.currentUser(), isNull);
    });

    test('throws when updating an unknown user', () async {
      expect(
        () => auth.updateProfile(userId: 'missing'),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
