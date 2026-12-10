# core

Technical foundations for **Siaga Sampah (SMPKL)**. Pure Dart only: no Flutter
widgets and no domain entities.

## Contents

- **Constants** — app metadata, shared regexes.
- **Exceptions** — typed `AppException` hierarchy and stable error codes.
- **Extensions** — date/time, string, and iterable helpers.
- **Network** — `ApiClient` abstraction, `ApiResponse`, and `ApiConfig` for the
  future REST integration.
- **Routing** — path normalization and a reusable `AuthRouteGuard`.
- **Utils**:
  - `CurrencyFormatter` (`Rp25.000`, `Rp650rb`)
  - `DateFormatter` (Indonesian dates, e.g. `27 Nov 2026 - 09.15 WIB`)
  - `MonthYear` period value object
  - `NikFormatter` (NIK masking)
  - `QrPayload` (`area:<uuid>`, `collector:<uuid>`, `resident:<uuid>`,
    `operation:<uuid>`)
  - `Uuid` (v4 generation and validation)
  - `Validators` (H-1 pickup date, 5/day quota, NIK, phone, email, password)
  - `VolumeConverter` (liters ↔ m³)

## Usage

```dart
import 'package:core/core.dart';

void main() {
  print(CurrencyFormatter.rupiah(25000)); // Rp25.000
  print(DateFormatter.formatDate(DateTime(2026, 11, 27))); // 27 Nov 2026
  print(VolumeConverter.formatCubicMeters(3.2)); // 3,20 m³
}
```

## Testing

```bash
cd packages/core
dart test
```
