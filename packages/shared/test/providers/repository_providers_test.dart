import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../test_helpers.dart';

void main() {
  group('repository providers', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [mockBehaviorConfigProvider.overrideWithValue(zeroConfig)],
      );
    });

    tearDown(() => container.dispose());

    test('expose mock implementations behind the contracts', () {
      expect(container.read(authRepositoryProvider), isA<MockAuthRepository>());
      expect(container.read(areaRepositoryProvider), isA<MockAreaRepository>());
      expect(
        container.read(residentRepositoryProvider),
        isA<MockResidentRepository>(),
      );
      expect(
        container.read(pickupRequestRepositoryProvider),
        isA<MockPickupRequestRepository>(),
      );
      expect(
        container.read(collectionScanRepositoryProvider),
        isA<MockCollectionScanRepository>(),
      );
      expect(container.read(duesRepositoryProvider), isA<MockDuesRepository>());
      expect(
        container.read(cashHandoverRepositoryProvider),
        isA<MockCashHandoverRepository>(),
      );
      expect(
        container.read(analyticsRepositoryProvider),
        isA<MockAnalyticsRepository>(),
      );
    });

    test('share one mock data source per container', () {
      final first = container.read(mockDataSourceProvider);
      final second = container.read(mockDataSourceProvider);

      expect(first, same(second));
    });

    test('session notifier updates the signed-in user', () {
      const user = UserProfile(id: 'user-1', role: Role.leader);

      container.read(sessionProvider.notifier).setUser(user);
      expect(container.read(sessionProvider), user);

      container.read(sessionProvider.notifier).clear();
      expect(container.read(sessionProvider), isNull);
    });
  });
}
