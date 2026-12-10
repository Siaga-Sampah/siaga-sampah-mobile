# AGENTS.md — Root AI Agent Engineering Instructions

> **Project**: Siaga Sampah (SMPKL) — Flutter Modular Monorepo  
> **Scope**: Global rules for all AI Agents working in this repository. App-specific rules live in `apps/<role>/AGENTS.md`.

---

## 1. Project Overview
Siaga Sampah is a 4-app Flutter monorepo for neighborhood (*RT*) waste collection management and sanitation dues transparency:
- `apps/collector` — Petugas (Waste Collector)
- `apps/leader` — Ketua RT (Neighborhood Leader)
- `apps/resident` — Warga (Resident)
- `apps/admin` — Administrator

**MVP Mode**: All 4 apps run on **Mock Data** via the Repository Pattern, architected for seamless future migration to a Cloud/REST backend.

---

## 2. Technology Stack
- **Flutter / Dart**: Latest stable SDK (Dart Workspaces + **Melos**).
- **State Management & DI**: **Riverpod** (`Provider`, `Notifier`, `AsyncNotifier`).
- **Navigation**: **`go_router`** (independent router per app).
- **Design System**: Material 3 foundations themed strictly via `DESIGN.md` and `packages/design_system`.
- **Testing**: `flutter_test`, `integration_test`, deterministic mock overrides.

---

## 3. Monorepo & Package Boundaries
Follow the strict unidirectional dependency graph defined in `docs/architecture/architecture.md`:
- `packages/core`: Pure Dart utilities, formatters (`Rp`, dates, NIK masking), exceptions, network abstractions, routing helpers. **No UI, no domain models.**
- `packages/design_system`: Tokens, `ThemeData`, typography, reusable widgets (`KpiSummaryCard`, `StatusPill`, `FilterBottomSheet`, buttons, inputs). **No business logic, no Riverpod, no repositories.**
- `packages/shared`: Domain entities, abstract `*Repository` contracts, `Mock*Repository` implementations, seeded `MockDataSource`, and Riverpod repository providers.
- `packages/features/*`: Reusable feature modules (`authentication`, `qr_scanner`, `analytics_charts`). **Never import another `features/*` or `apps/*` package.**
- `apps/*`: Role-specific screens, `go_router` configuration, role navigation shell, `main.dart`. **Never import another `apps/*` package.**

---

## 4. Architecture & Coding Standards
1. **Layering**: `Presentation (Widget)` -> `Riverpod Notifier` -> `Repository Contract` -> `Repository Impl` -> `Data Source`.
2. **No Logic in Widgets**: Widgets only watch Riverpod providers and call notifier methods. Validation, formatting, and state transitions belong in notifiers/services/core.
3. **Immutability**: Domain models and state classes must be immutable (`const` constructors, `copyWith`, value equality).
4. **Repository Pattern**: Never expose mock-specific classes or JSON DTOs to Presentation or Notifiers. Always program against abstract repository interfaces in `packages/shared`.
5. **Typed Errors**: Throw and catch typed `AppException` subclasses from `packages/core`.
6. **Code Quality**: Keep functions small, avoid duplicating UI/logic across apps (extract to `design_system`, `core`, or `shared`), and document non-obvious *why*s.

---

## 5. State Management & Navigation Rules
- Override repository providers in `ProviderScope` at app startup (`main.dart`) or in tests.
- Every app owns its `GoRouter` with an auth redirect guard and `StatefulShellRoute.indexedStack` for its bottom navigation tabs.
- Never couple one app's router to another app.

---

## 6. UI/UX Rules (`DESIGN.md`)
- **Theme**: Follow `DESIGN.md` strictly—Deep Forest Teal (`#0D6E5B` / `#094D40`), Light Mode primary, `#FFFFFF` cards with `1px` `#E5E7EB` borders, minimal shadows.
- **UI States**: Every async screen must handle **Loading**, **Empty**, **Error**, and **Success/Populated** states.
- **Accessibility**: Minimum touch target `44pt` (iOS) / `48dp` (Android); never rely on color alone for status (always include text labels).
- **Language**: UI copy is in **Indonesian** matching the Figma references (`Dashboard`, `Analytic`, `Iuran`, `Pengajuan`, `Scan QRIS`, etc.). Documentation and code (identifiers, comments, commit messages) use **English**.

---

## 7. Testing Requirements
- **Unit tests**: Domain validators, mock repositories, and Riverpod notifiers (`0ms` mock delay).
- **Widget tests**: `design_system` components and role screens covering loading, empty, error, and populated states.
- **Integration tests**: Critical end-to-end flows per role using deterministic mock repositories.

---

## 8. Development Workflow & Restrictions
- Before implementing new features, read `docs/requirements/requirements.md`, `docs/architecture/architecture.md`, `DESIGN.md`, and `docs/open-questions.md`.
- For any data model, database, or HTTP endpoint work, `docs/database/erd.md` and `docs/api/README.md` (+ the feature/role files under `docs/api/`) are the authoritative contract; keep Dart DTOs/mappers aligned with their snake_case wire format.
- Run `melos bootstrap`, `melos run analyze`, and `melos run test` after package or dependency changes.
- Always update the affected package's `CHANGELOG.md` when changing that package.
- **Restrictions**:
  - Do NOT create circular dependencies or a single monolithic shared package.
  - Do NOT put role-specific business rules inside `packages/design_system`.
  - Do NOT invent backend infrastructure outside MVP scope.
  - Do NOT silently resolve items in `docs/open-questions.md` without approval.
