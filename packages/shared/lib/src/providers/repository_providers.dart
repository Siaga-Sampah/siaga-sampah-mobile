import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_area_repository.dart';
import '../data/mock_auth_repository.dart';
import '../data/mock_behavior_config.dart';
import '../data/mock_cash_handover_repository.dart';
import '../data/mock_collection_scan_repository.dart';
import '../data/mock_data_source.dart';
import '../data/mock_dues_repository.dart';
import '../data/mock_pickup_request_repository.dart';
import '../data/mock_resident_repository.dart';
import '../data/mock_analytics_repository.dart';
import '../models/user_profile.dart';
import '../repositories/analytics_repository.dart';
import '../repositories/area_repository.dart';
import '../repositories/auth_repository.dart';
import '../repositories/cash_handover_repository.dart';
import '../repositories/collection_scan_repository.dart';
import '../repositories/dues_repository.dart';
import '../repositories/pickup_request_repository.dart';
import '../repositories/resident_repository.dart';

/// Latency/error configuration for mock repositories.
final mockBehaviorConfigProvider = Provider<MockBehaviorConfig>(
  (ref) => const MockBehaviorConfig(),
);

/// Seeded in-memory store shared by all mock repositories.
final mockDataSourceProvider = Provider<MockDataSource>(
  (ref) => MockDataSource.seeded(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => MockAuthRepository(
    ref.watch(mockDataSourceProvider),
    ref.watch(mockBehaviorConfigProvider),
  ),
);

final areaRepositoryProvider = Provider<AreaRepository>(
  (ref) => MockAreaRepository(
    ref.watch(mockDataSourceProvider),
    ref.watch(mockBehaviorConfigProvider),
  ),
);

final residentRepositoryProvider = Provider<ResidentRepository>(
  (ref) => MockResidentRepository(
    ref.watch(mockDataSourceProvider),
    ref.watch(mockBehaviorConfigProvider),
  ),
);

final pickupRequestRepositoryProvider = Provider<PickupRequestRepository>(
  (ref) => MockPickupRequestRepository(
    ref.watch(mockDataSourceProvider),
    ref.watch(mockBehaviorConfigProvider),
  ),
);

final collectionScanRepositoryProvider = Provider<CollectionScanRepository>(
  (ref) => MockCollectionScanRepository(
    ref.watch(mockDataSourceProvider),
    ref.watch(mockBehaviorConfigProvider),
  ),
);

final duesRepositoryProvider = Provider<DuesRepository>(
  (ref) => MockDuesRepository(
    ref.watch(mockDataSourceProvider),
    ref.watch(mockBehaviorConfigProvider),
  ),
);

final cashHandoverRepositoryProvider = Provider<CashHandoverRepository>(
  (ref) => MockCashHandoverRepository(
    ref.watch(mockDataSourceProvider),
    ref.watch(mockBehaviorConfigProvider),
  ),
);

final analyticsRepositoryProvider = Provider<AnalyticsRepository>(
  (ref) => MockAnalyticsRepository(
    ref.watch(mockDataSourceProvider),
    ref.watch(mockBehaviorConfigProvider),
  ),
);

/// The signed-in user for the current app session.
final sessionProvider = NotifierProvider<SessionNotifier, UserProfile?>(
  SessionNotifier.new,
);

/// Mutable session state shared across screens.
class SessionNotifier extends Notifier<UserProfile?> {
  @override
  UserProfile? build() => null;

  void setUser(UserProfile? user) => state = user;

  void clear() => state = null;
}
