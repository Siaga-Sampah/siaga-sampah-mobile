# shared

Shared domain layer for the four **Siaga Sampah (SMPKL)** Flutter apps:
immutable models, repository contracts, seeded mock repositories, business
policies, and Riverpod providers.

## Contents

- **Models** (`Area`, `UserProfile`, `PickupRequest`, `CollectionScan`,
  `DuesPayment`, `CashHandover`, analytics read models, receipts, enums).
- **Repository contracts**:
  `AuthRepository`, `AreaRepository`, `ResidentRepository`,
  `PickupRequestRepository`, `CollectionScanRepository`, `DuesRepository`,
  `CashHandoverRepository`, `AnalyticsRepository`.
- **Mock data layer**: `MockDataSource.seeded()`, `MockBehaviorConfig`, and a
  `Mock*Repository` implementation for each contract.
- **Policies & services**: `PickupPolicy` (H-1 + 5/day quota),
  `ReceiptBuilder`.
- **Riverpod providers**: one per repository plus `sessionProvider`.

Presentation and notifiers depend on the contracts, never on the mock classes.
Switching to a real API later means adding `Api*Repository` implementations and
overriding the providers.

## Usage

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';

void main() {
  runApp(
    ProviderScope(
      overrides: [
        // Tests use zero latency; apps keep the default 300 ms.
        mockBehaviorConfigProvider.overrideWithValue(
          const MockBehaviorConfig.zero(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}
```

## Testing

```bash
cd packages/shared
flutter test
```
