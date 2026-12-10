import 'package:shared/shared.dart';

final DateTime testNow = DateTime(2026, 11, 27, 9);

const MockBehaviorConfig zeroConfig = MockBehaviorConfig.zero();

MockDataSource createDataSource() => MockDataSource.seeded(now: testNow);
