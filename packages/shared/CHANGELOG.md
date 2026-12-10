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
