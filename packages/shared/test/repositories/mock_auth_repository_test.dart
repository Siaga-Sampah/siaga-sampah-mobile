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
    test('logs in the administrator with email and password', () async {
      final user = await auth.loginAdmin(
        identifier: 'admin@siaga-sampah.id',
        password: 'admin',
      );

      expect(user.role, Role.admin);
      expect(await auth.currentUser(), user);
      expect(data.currentUser, user);
    });

    test('logs in the administrator with phone and password', () async {
      final withPhone = data.users.first.copyWith(phone: '081234567890');
      data.users[0] = withPhone;

      final user = await auth.loginAdmin(
        identifier: '081234567890',
        password: 'admin',
      );

      expect(user.id, withPhone.id);
    });

    test('rejects wrong credentials and empty fields', () async {
      expect(
        () => auth.loginAdmin(
          identifier: 'admin@siaga-sampah.id',
          password: 'wrong',
        ),
        throwsA(isA<AuthException>()),
      );
      expect(
        () => auth.loginAdmin(identifier: ' ', password: ''),
        throwsA(isA<ValidationException>()),
      );
    });

    test('rejects an inactive account', () async {
      final admin = data.users.first;
      data.users[0] = admin.copyWith(active: false);

      expect(
        () => auth.loginAdmin(
          identifier: 'admin@siaga-sampah.id',
          password: 'admin',
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('logs in the Leader by scanning a leader: QR', () async {
      final area = data.areas[2];
      final leader = data.findUserByRole(Role.leader, areaId: area.id)!;
      final rawQr = QrPayload(
        type: QrPayloadType.leader,
        id: leader.loginQrId!,
      ).encode();

      final user = await auth.loginWithQr(rawQr: rawQr, role: Role.leader);

      expect(user.id, leader.id);
      expect(user.areaId, area.id);
    });

    test('logs in the Collector by scanning a collector: QR', () async {
      final area = data.areas[2];
      final collector = data.findUserByRole(Role.collector, areaId: area.id)!;
      final rawQr = QrPayload(
        type: QrPayloadType.collector,
        id: collector.loginQrId!,
      ).encode();

      final user = await auth.loginWithQr(rawQr: rawQr, role: Role.collector);

      expect(user.role, Role.collector);
      expect(user.areaId, area.id);
    });

    test('logs in an existing Resident by scanning a resident: QR', () async {
      final area = data.areas[2];
      final resident = data.residentsIn(area.id).first;
      final rawQr = QrPayload(
        type: QrPayloadType.resident,
        id: resident.loginQrId!,
      ).encode();

      final user = await auth.loginWithQr(rawQr: rawQr, role: Role.resident);

      expect(user.id, resident.id);
      expect(user.isProfileComplete, isTrue);
    });

    test('rejects an unknown resident QR instead of creating a user', () async {
      final qr = Uuid.v4();
      final rawQr = QrPayload(type: QrPayloadType.resident, id: qr).encode();

      expect(
        () => auth.loginWithQr(rawQr: rawQr, role: Role.resident),
        throwsA(isA<NotFoundException>()),
      );
      expect(data.users.any((user) => user.loginQrId == qr), isFalse);
    });

    test('rejects malformed QR and mismatched payload types', () async {
      expect(
        () => auth.loginWithQr(rawQr: 'not-a-qr', role: Role.leader),
        throwsA(isA<ValidationException>()),
      );

      final leader = data.findUserByRole(Role.leader)!;
      final leaderQr = QrPayload(
        type: QrPayloadType.leader,
        id: leader.loginQrId!,
      ).encode();
      expect(
        () => auth.loginWithQr(rawQr: leaderQr, role: Role.collector),
        throwsA(isA<AuthException>()),
      );
      expect(
        () => auth.loginWithQr(rawQr: leaderQr, role: Role.admin),
        throwsA(isA<AuthException>()),
      );
    });

    test('updates the profile and clears it on logout', () async {
      final user = await auth.loginAdmin(
        identifier: 'admin@siaga-sampah.id',
        password: 'admin',
      );

      final updated = await auth.updateProfile(
        userId: user.id,
        name: 'Admin Baru',
        address: 'Jl. Melati No. 1',
        familyCount: 2,
        photoKey: 'avatar-admin.png',
      );
      expect(updated.name, 'Admin Baru');
      expect(updated.address, 'Jl. Melati No. 1');
      expect(updated.familyCount, 2);
      expect(updated.photoKey, 'avatar-admin.png');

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
