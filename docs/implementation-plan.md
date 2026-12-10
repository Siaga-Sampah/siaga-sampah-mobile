# Implementation Plan — Siaga Sampah (SMPKL) Mobile

> **Scope**: MVP / Prototype for the four Flutter apps (`collector`, `leader`, `resident`, `admin`).
> **Data mode**: Mock Data behind the Repository Pattern. No real API in this phase.
> **Migration guarantee**: after the real API exists, only the repository implementation and the
> Riverpod provider override change; screens, notifiers, and the design system stay untouched.
>
> **Primary sources of truth**: `AGENTS.md`, `DESIGN.md`, `docs/requirements/requirements.md`,
> `docs/architecture/architecture.md`, `docs/open-questions.md`.
> If this plan conflicts with those documents, the documents win.

---

## 1. Guiding Constraints

1. **MVP / Prototype first** — every screen must run on seeded mock data.
2. **Repository Pattern is mandatory** — presentation and notifiers only know abstract contracts
   from `packages/shared`; mock implementations are injected via Riverpod overrides.
3. **Strict dependency direction**:
   `apps/* → features/* → shared → core / design_system`.
4. **No cross-app imports**, no sibling `features/*` imports.
5. **Every async screen handles Loading, Empty, Error, Populated.**
6. **UI copy is Indonesian**, matching the Figma references.
7. **Design System first** (per project decision), followed by Domain/Mock/Repositories.
8. **Tests use `0ms` mock latency** and deterministic providers.

---

## 2. Phase Overview

| Phase | Focus | Main packages | Depends on |
| :--- | :--- | :--- | :--- |
| **0** | Workspace foundations & core primitives | `packages/core`, tooling | — |
| **1** | **Design System** | `packages/design_system` | Phase 0 |
| **2** | **Domain, Mock Data & Repositories** | `packages/shared` | Phase 0 |
| **3** | Reusable feature modules | `packages/features/*` | Phases 1–2 |
| **4** | Role apps | `apps/*` | Phases 1–3 |
| **5** | Cross-role integration & polish | all | Phase 4 |
| **6** | API migration readiness | `packages/shared` | Phase 5 |

> Phases 1 and 2 are deliberately ordered Design System → Domain, as requested.
> Phase 0 is a small prerequisite so both phases have a stable base (exceptions, formatters,
> lints, dependencies).

---

## 3. Phase 0 — Workspace Foundations & Core Primitives

**Goal**: a clean, analyzable workspace with the technical primitives every package needs.

### Tasks
- [ ] Add dependencies at workspace level (each package declares only what it uses):
  - State/DI: `flutter_riverpod`
  - Navigation: `go_router`
  - Utilities: `uuid`, `intl`
  - UI/feature: `qr_flutter`, `mobile_scanner`, `camera`, `path_provider`, `fl_chart`
  - Dev/test: `mocktail`, `flutter_lints`, `flutter_test`
- [ ] Keep Melos scripts in the root `pubspec.yaml` (`analyze`, `test`, `format`).
- [ ] `packages/core`:
  - [ ] `AppException` hierarchy (`ValidationException`, `AuthException`, `QuotaExceededException`,
        `NotFoundException`, `ConflictException`, `UnexpectedException`) with typed codes/messages.
  - [ ] Formatters: Rupiah (`Rp25.000`), Indonesian dates, NIK masking.
  - [ ] Validators: H-1 date rule, 5-requests/day quota, required fields, QR payload shape.
  - [ ] UUID/QR payload helpers and routing helpers.
  - [ ] Unit tests for formatters and validators.
- [ ] `analysis_options.yaml` aligned across packages; `melos run format` clean.

### Exit criteria
`melos bootstrap` succeeds, `melos run analyze` is clean, `packages/core` tests pass.

---

## 4. Phase 1 — Design System (`packages/design_system`)

**Goal**: the complete visual language from `DESIGN.md`, testable without any business logic.

### 4.1 Tokens
- [ ] Colors: Primary `#0D6E5B`, Primary Dark `#094D40`, Primary Tint `#E6F4F1`,
      Background `#F4F7F6`, Surface `#FFFFFF`, Text Primary `#111827`,
      Text Secondary `#6B7280`, Border `#E5E7EB`,
      Success `#047857`/`#D1FAE5`, Warning `#B45309`/`#FEF3C7`,
      Error `#DC2626`/`#FEE2E2`, Info `#0369A1`/`#E0F2FE`,
      Scanner Overlay `#0B2E26`.
- [ ] Spacing scale (4-pt): `xs 4`, `sm 8`, `md 12`, `lg 16`, `xl 24`, `xxl 32`.
- [ ] Radii: card `16`, button/input `12`, pill `999`, sheet top `20–24`.
- [ ] Typography scale: Large Title, Title, Body, Caption, Small.
- [ ] Touch-target tokens: `44pt` iOS / `48dp` Android.

### 4.2 Theme
- [ ] `AppTheme.light` using Material 3 `ThemeData`, Forest Teal color scheme.
- [ ] Deferred dark-mode placeholder (documented, not implemented in MVP).
- [ ] Theme extensions for semantic status colors.

### 4.3 Components
- [ ] Buttons: Primary, Secondary (outlined), Ghost/text link, FAB.
- [ ] Card + **KPI Summary Banner** (dark teal, 2–3 metric columns, dividers).
- [ ] **Status Pill** (color + explicit Indonesian label, never color-only).
- [ ] Inputs: text field, password field, search bar, dropdown.
- [ ] List Item (avatar/initials/RT chip + trailing status/chevron).
- [ ] Modal Bottom Sheet wrapper (handle, close, title, action row).
- [ ] App Header (greeting subtitle, bold title, role pill, optional bell).
- [ ] Navigation: bottom nav bar item styling (3–5 items), active tint pill.
- [ ] State widgets: `LoadingState`, `EmptyState`, `ErrorState` (with retry).
- [ ] Layout helpers: safe-area scaffold, section spacing, form scaffold.

### 4.4 Tests
- [ ] Widget tests for every component (default/disabled/selected/long-text).
- [ ] Golden-free snapshot tests where practical (text scaling, semantic labels).

### Exit criteria
All components render standalone in a gallery/example screen; no Riverpod or repository imports
inside `design_system`; `melos run test` for the package passes.

---

## 5. Phase 2 — Domain, Mock Data & Repositories (`packages/shared`)

**Goal**: the whole business model works headlessly and is unit-tested before any app screen.

### 5.1 Domain models (immutable)

> Backend target shapes are in [docs/database/erd.md](database/erd.md); wire contracts in [docs/api/README.md](api/README.md). The Dart models and mock repositories in `packages/shared` have already been aligned with these names; the remaining API migration work is the DTO/HTTP layer (snake_case JSON ↔ camelCase Dart).
- [ ] `Area` → `id`, `areaQrId`, `rtNo`, `rwNo`, `subDistrict`, `district`, `city`, `active`.
- [ ] `UserProfile` → `users` + role profile: `id`, `role`, `email?`, `phone?`, `password` (hash), `active`, profile `id`, `userId`, `name?`, `photoKey?`, `areaId?`, `loginQrId?`, `address?`, `familyCount`.
- [ ] `PickupRequest` → `id`, `areaId`, `userId`, `userName`, `userAddress`, `eventType`, `pickupDate`, `status` (`submitted`/`scheduled`/`completed`/`rejected`), `reviewedBy?`, `reviewedAt?`, `rejectionReason?`, `completedBy?`, `completedAt?`, `notes?`. **Remove `pickupTime` and `reviewed`.**
- [ ] `CollectionScan` → `id`, `areaId`, `userId`, `startedAt`, `startPhotoKey`, `completedAt?`, `completionPhotoKey?`, `estimatedVolume?`, `volumeLiters?`, `dominantCategory?`, `status` (`in_progress`/`completed`).
- [ ] `DuesPayment` → `id`, `areaId`, `userId`, `userName`, `userAddress`, `periodMonth`, `periodYear`, `amount`, `method`, `status` (`unpaid`/`pending`/`paid`/`rejected`), `token?`, `paidAt?`, `confirmedBy?`, `confirmedAt?`, `rejectionReason?`.
- [ ] `CashHandover` → `id`, `areaId`, `giverId`, `recipientId`, `amount`, `proofPhotoKey`, `status` (`waiting_confirmation`/`confirmed`), `submittedAt`, `confirmedAt?`.
- [ ] Analytics summary models (operational, dues, volume composition) with `*_volume` fields (unit m³).
- [ ] Enums: `Role`, `PickupStatus` (4 values), `PaymentStatus` (`pending`), `HandoverStatus`, `CollectionStatus`, `WasteCategory`, `EstimatedVolume` (`small` = 120 L, `medium` = 320 L, `large` = 450 L, `extraLarge` = 800 L). Wire values are snake_case.
- [ ] DTO mappers: snake_case JSON ↔ camelCase Dart; QR type `leader` must be added alongside `area`/`collector`/`resident`.
- [ ] `copyWith`, value equality, `toString` for debugging.

### 5.2 Repository contracts
- [ ] `AuthRepository`, `AreaRepository`, `ResidentRepository`, `PickupRequestRepository`,
      `CollectionScanRepository`, `DuesRepository`, `CashHandoverRepository`, `AnalyticsRepository`.
- [ ] Contracts return domain types and throw `AppException` subclasses only.

### 5.3 Mock data layer
- [ ] `MockDataSource` seeded with realistic Indonesian data
      (`RT 03 / RW 02 · Kel. Melati · Kec. Sukamaju · Kota Bekasi`, resident names,
      `Rp25.000` monthly dues, Small/Medium/Large/Extra Large scans).
- [ ] `MockBehaviorConfig` latency (`300ms` default, `0ms` in tests) and optional error injection.
- [ ] Stable, deterministic UUID seed data for QR payloads.

### 5.4 Mock repositories (business rules)
- [ ] Auth: Admin email/phone + password; UUID validation for `area:` / `leader:` / `collector:` / `resident:` login QR payloads.
- [ ] Pickup: enforce `pickupDate >= today + 1 day` (H-1) and `count(areaId, date) < 5`; 4 statuses only; Collector completes `scheduled` tasks directly (no QR, no cancel).
- [ ] Day filtering: Leader sees `>= today`; Collector sees `== today` and `scheduled` only.
- [ ] Dues: `unpaid → pending → paid | rejected`; generate `TUN-YYMM-NNN` token + `paid_at` on submit; Leader validates by token then confirms.
- [ ] Handover: Leader submit → `waiting_confirmation`; Collector confirm → `confirmed`.
- [ ] Resident first login: name/address required, then appears in Leader's resident list.
- [ ] Area creation generates `AreaID` + `leader:` + `collector:` login QRs (schema supports many collectors).

### 5.5 Riverpod providers
- [ ] Repository providers (one per contract) with mock defaults.
- [ ] Session provider (current user/role/area).
- [ ] Override strategy documented for `main.dart` and tests.

### 5.6 Tests
- [ ] Model equality/copy tests.
- [ ] H-1 and quota validator tests (boundary: today, tomorrow, 5th vs 6th request).
- [ ] Day-filtering tests for Leader/Collector.
- [ ] Dues and handover state-machine tests.
- [ ] Cross-role transition test (Resident submits → Leader approves → Collector sees it).

### Exit criteria
All mock repositories behave per requirements with `0ms` latency; `packages/shared` tests pass;
no UI dependency leaks into the domain layer.

---

## 6. Phase 3 — Reusable Feature Modules (`packages/features/*`)

### 3.1 `qr_scanner`
- [ ] Camera viewfinder with dark overlay (`#0B2E26`), frame, torch toggle.
- [ ] Injectable scanner abstraction so widget tests use a fake scanner.
- [ ] Handles permission denied / invalid QR / camera error states.

### 3.2 `authentication`
- [ ] Admin email-or-phone + password login screen (no username field).
- [ ] QR login flows for Leader (`leader:`), Collector (`collector:`), Resident (`resident:`); add the `leader` QR type.
- [ ] Simple `Profil` screen shared across roles (role label, editable name/photo key, area info, logout).

### 3.3 `analytics_charts`
- [ ] Shared bar/line chart wrappers and period filter sheet on top of the design system.

### Exit criteria
Each feature module is independently testable; no imports of `apps/*` or sibling features.

---

## 7. Phase 4 — Role Apps (`apps/*`)

Recommended order: **admin → resident → leader → collector** (simple to complex, follows the
data lifecycle: Area creation → resident onboarding → approval → collection).

Per app, always in this order:
1. `main.dart` with `ProviderScope` overrides + `AppTheme`.
2. `go_router` with auth redirect guard + `StatefulShellRoute.indexedStack`.
3. Navigation shell (role tab count from `DESIGN.md`).
4. Screens from the inventory in `requirements.md` §6.
5. Loading / Empty / Error / Populated for every async screen.

### 4.1 Admin (`apps/admin`) — tabs: Dashboard, Analytic, Profil
- [ ] `ADM-01` Login Administrator (email or phone + password).
- [ ] `ADM-02` Dashboard (KPI, searchable Area list, `+` FAB).
- [ ] `ADM-03` Kelola/Tambah/Edit Area sheets + `AreaID` / `leader:` / `collector:` QR view/regenerate.
- [ ] `ADM-04` Analytic (cross-RT operational + deposit recap).
- [ ] `ADM-05` Profil.

### 4.2 Resident (`apps/resident`) — tabs: Dashboard, Pengajuan, Pembayaran, History
- [ ] `RES-01` Scan `resident:` QR login.
- [ ] `RES-02` Lengkapi Data Warga (first login).
- [ ] `RES-03` Dashboard (KPI, approval banner, 4-step stepper, CTA).
- [ ] `RES-04` Pengajuan (H-1 date + 5/day quota feedback).
- [ ] `RES-05` Pembayaran (cash only, `Transfer Bank` shown but disabled).
- [ ] `RES-06` History + Detail Pembayaran (receipt download stub).
- [ ] `RES-07` Profil.

### 4.3 Leader (`apps/leader`) — tabs: Dashboard, Task, Iuran, Data Warga, Analytic
- [ ] `LDR-01` Scan `leader:` QR login.
- [ ] `LDR-02` Dashboard (KPI, cash confirmations, `AreaID` QR, `Serah Terima Kas`).
- [ ] `LDR-03` Task (day-grouped today+future, max 5/day, detail sheet, Terima/Tolak).
- [ ] `LDR-04` Iuran (status/month/year filters).
- [ ] `LDR-05` Data Warga (`resident:` QR generation + registered list).
- [ ] `LDR-06` Serah Terima Kas sheet (amount + photo proof).
- [ ] `LDR-07` Analytic (3 sub-tabs).
- [ ] `LDR-08` Profil.

### 4.4 Collector (`apps/collector`) — tabs: Dashboard, Task, Scan QRIS, Analytic
- [ ] `COL-01` Scan `collector:` QR login.
- [ ] `COL-02` Dashboard (2-column KPI, today's approved pickups, scan proof list + filters,
      deposit confirmation banner).
- [ ] `COL-03` Scan QRIS `01 Mulai` (AreaID + live photo) / `02 Selesai`
      (AreaID + live photo + volume enum `small`/`medium`/`large`/`extraLarge`).
- [ ] `COL-04` Konfirmasi Setoran Kas sheet (amount + proof → confirm).
- [ ] `COL-05` Analytic (`*_volume` fields).
- [ ] `COL-06` Profil.
- [ ] `COL-07` Task list (today's `scheduled` pickups, detail, mark `completed` directly — no cancel/reject).

### Exit criteria
Each app runs independently on mock data, follows its Figma-derived tab structure, and passes
widget tests for its screens' four states.

---

## 8. Phase 5 — Cross-Role Integration & Polish

- [ ] Integration tests using deterministic mock overrides:
  - QR onboarding hierarchy (Admin → Leader → Resident → Collector).
  - Resident submit → Leader approve → Collector today's list.
  - Resident cash pay → Leader confirm → Leader handover → Collector confirm.
  - Collector `Mulai` → `Selesai` with photo + volume.
- [ ] Accessibility pass: touch targets, dynamic font scaling, text + color status.
- [ ] Performance pass: 60fps lists, no unnecessary rebuilds.
- [ ] Copy review: Indonesian labels match Figma.
- [ ] Update `docs/open-questions.md` for any new conflict found against the PDFs.

---

## 9. Phase 6 — API Migration Readiness (later, when the real API exists)

1. [ ] Add `*Dto` models + mappers in `packages/shared` (or a future `packages/data_remote`).
2. [ ] Implement `Api*Repository` against the same contracts.
3. [ ] Add `--dart-define=USE_MOCK=false` switch in each app's `main.dart`.
4. [ ] Keep `Mock*Repository` for tests and offline demos.
5. [ ] Zero changes required in `apps/*/screens`, `design_system`, or UI notifiers.

---

## 10. Testing Strategy

| Type | Scope | Rules |
| :--- | :--- | :--- |
| Unit | Models, validators, mock repos, notifiers | `0ms` latency, deterministic seeds |
| Widget | Design-system components, forms, four states, role screens | `ProviderScope` overrides |
| Integration | End-to-end role journeys and cross-role flows | Deterministic mock repositories |

Definition of done for every feature:
- [ ] Analyzer clean, formatted.
- [ ] Unit/widget tests for the happy path and edge rules.
- [ ] Loading/Empty/Error/Populated handled.
- [ ] No business logic in widgets.
- [ ] No cross-app or cross-feature imports.

---

## 11. Risks & Notes

- **Figma exports are flattened**: exact hex/font values are `[ESTIMATED]` (see `OQ-008`); design
  tokens may need fine-tuning later.
- **Camera/QR hardware**: real scanning and live photo proof need a physical device; use
  abstractions + fakes in tests.
- **Cross-role state in MVP**: apps are independent executables without a backend; transitions are
  verified through shared deterministic tests, not live synchronization (`architecture.md` §5.3).
- **"QRIS" naming**: UI copy follows Figma (`QRIS`) per `OQ-009` even though it is a QR code.
- **Design/spec reconciliation**: the PNG/Figma conflicts resolved on 10 Dec 2026 are recorded in
  `docs/open-questions.md` (`OQ-010`–`OQ-014`). Check them before implementing navigation, resident
  forms, or volume input.
- **Dark mode** is deferred; only the scanner overlay is dark in MVP.
