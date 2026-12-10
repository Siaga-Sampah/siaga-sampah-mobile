## Unreleased

### Added
- `QrPayloadType.leader` for the `leader:<uuid>` login QR issued by Admin.

## 1.0.0

### Added
- Typed `AppException` hierarchy (`ValidationException`, `AuthException`,
  `QuotaExceededException`, `NotFoundException`, `ConflictException`,
  `NetworkException`, `PermissionException`, `UnexpectedException`) with stable
  machine-readable `ExceptionCode`s.
- Shared constants and regular expressions for NIK, phone, e-mail, UUID, and
  application metadata.
- Extensions for `DateTime` (date-only, same-date check, month arithmetic),
  `String` (blank checks, capitalization), and `Iterable` (`groupBy`, `sumBy`,
  `sortedBy`).
- Formatters:
  - `CurrencyFormatter` for full and compact Rupiah (`Rp25.000`, `Rp650rb`).
  - `DateFormatter` for Indonesian dates and times
    (`27 Nov 2026 - 09.15 WIB`).
  - `NikFormatter` for masked NIK display.
  - `VolumeConverter` for liters ↔ cubic meters.
- `MonthYear` immutable period value object for dues and analytics filters.
- `Uuid` v4 generation/validation and `QrPayload` parsing/encoding
  (`area:<uuid>`, `collector:<uuid>`, `resident:<uuid>`, `operation:<uuid>`).
- `Validators` for H-1 pickup dates, 5-requests/day quota, NIK, phone, e-mail,
  password, and positive numbers.
- Routing helpers: `RoutePath` normalization and reusable `AuthRouteGuard`.
- Network abstractions for the future REST integration: `ApiClient`,
  `ApiConfig`, and `ApiResponse`.
- Unit tests covering exceptions, extensions, formatters, validators, QR
  payloads, UUIDs, periods, routing, volume conversion, and network helpers.

### Removed
- Boilerplate `Awesome` class and default counter test.

### Changed
- Package description, README, and example updated to document the real API.
