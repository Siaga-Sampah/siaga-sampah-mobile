## Unreleased

### Changed
- Aligned the domain layer with the revised ERD/API contract (`docs/database/erd.md`, `docs/api/README.md`):
  - `UserProfile` now carries account fields (`email`, `phone`, `password`, `active`) and flattened role-profile fields (`profileId`, `areaId`, `loginQrId`, `name`, `photoKey`, `address`, `familyCount`); `blockAddress` → `address`.
  - Admin login uses an `identifier` (email or phone) instead of `username`; Leader signs in with a `leader:` QR.
  - `PickupStatus` reduced to `submitted`, `scheduled`, `completed`, `rejected`; `pickupTime` removed; `residentId/residentName/address` → `userId/userName/userAddress`; added `completedBy`/`completedAt` and `complete()`.
  - `CollectionScan` photo fields → `startPhotoKey` / `completionPhotoKey`.
  - `PaymentStatus.pendingConfirmation` → `pending`; `DuesPayment` uses `userId`/`userName`; handover fields → `giverId`/`recipientId`, `amount`, `proofPhotoKey`.
  - Analytics volume fields renamed to `totalVolume`, `organicVolume`, `inorganicVolume`, `mixedVolume`, `predictedVolume`, and `volume` on trend/area rows.
- `ResidentRepository.generateResidentQr`/`getUnassignedResidentQrCodes` replaced by `createResident(areaId)`, which creates the account and profile together with a login QR.
- `DuesRepository.getPendingConfirmations` → `getPending`.

## 0.0.1

### Added
- Immutable domain models and enums: `Area`, `UserProfile`, `PickupRequest`,
  `CollectionScan`, `DuesPayment`, `CashHandover`, analytics read models, and
  `PaymentReceipt`.
- Repository contracts for auth, areas, residents, pickup requests, collection
  scans, dues, cash handovers, and analytics.
- Seeded `MockDataSource` with Indonesian RT data and `MockBehaviorConfig` for
  latency/error injection.
- Mock repository implementations with MVP business rules:
  - H-1 pickup date and 5-requests/day quota.
  - Leader sees today/future requests; Collector sees today's approved tasks.
  - Dues flow `unpaid -> pendingConfirmation -> paid | rejected`.
  - Cash handover `waitingConfirmation -> confirmed`.
  - UUID QR auth for Area, Collector, and Resident IDs.
- `PickupPolicy` and `ReceiptBuilder` shared services.
- Riverpod repository providers and `sessionProvider`.
- `EstimatedVolume` mapping for 120 L / 320 L / 450 L / 800 L.
