# Siaga Sampah Mobile (SMPKL)

**Sistem Manajemen & Pelaporan Kebersihan Lingkungan (SMPKL)** — A Flutter modular monorepo for neighborhood (*Rukun Tetangga* / RT) waste collection management, operational QR verification, and sanitation dues transparency.

The system consists of **four independent Flutter applications** sharing core utilities, design system, domain contracts, and reusable features via **Melos** and Dart Workspaces:
- `apps/collector` — **Petugas** (Waste Collector)
- `apps/leader` — **Ketua RT** (Neighborhood Leader)
- `apps/resident` — **Warga** (Resident)
- `apps/admin` — **Administrator** (Service Manager)

---

## Documentation Index
- [AGENTS.md](AGENTS.md) — Global AI Agent engineering instructions (and role-specific `apps/*/AGENTS.md`)
- [DESIGN.md](DESIGN.md) — Adapted UI/UX design system & Figma-derived theme tokens
- [Requirements Specification](docs/requirements/requirements.md) — Functional/non-functional requirements, workflows, and screen inventory
- [Architecture Specification](docs/architecture/architecture.md) — Monorepo boundaries, Riverpod, `go_router`, Repository Pattern, and Mock-to-API migration
- [Database ERD](docs/database/erd.md) — PostgreSQL schema (tables, keys, relationships, indexes) for the future backend — **authoritative data model (revised 2026-12-11)**
- [API Contract](docs/api/README.md) — REST/JSON endpoint contracts, Bearer auth, validation, examples, and per-role flows — **authoritative HTTP contract (revised 2026-12-11)**
- [Open Questions & Conflicts](docs/open-questions.md) — Unresolved conflicts between `Laporan_Konsep.pdf` and the Figma exports, plus approved revisions `OQ-015`–`OQ-022`

---

## Prerequisites
- **Flutter SDK**: Latest stable release
- **Dart SDK**: Latest stable release (bundled with Flutter)
- **Melos**: Global CLI (`dart pub global activate melos`)
- **Platform Tooling**:
  - Android: Android Studio / Android SDK & Java 17+
  - iOS (macOS only): Xcode & CocoaPods

---

## Installation & Melos Bootstrap

> **Note**: The Flutter/Dart workspace packages are already initialized. Melos is configured through the root `pubspec.yaml` (`workspace:` members and `melos:` scripts), so no separate `melos.yaml` is required.

```bash
# 1. Activate Melos globally
dart pub global activate melos

# 2. Bootstrap all workspace packages and link local dependencies
melos bootstrap
```

---

## Running Individual Applications

Each application is independently executable:

```bash
# Petugas (Collector)
flutter run --target=apps/collector/lib/main.dart

# Ketua RT (Leader)
flutter run --target=apps/leader/lib/main.dart

# Warga (Resident)
flutter run --target=apps/resident/lib/main.dart

# Administrator (Admin)
flutter run --target=apps/admin/lib/main.dart
```

*(Or run directly from each app directory, e.g. `cd apps/collector && flutter run`.)*

---

## Testing & Static Analysis

```bash
# Run static analysis across all packages and apps
melos run analyze

# Run unit & widget tests across all packages and apps
melos run test
```

---

## Build Commands

Each app builds independently into its own Android APK/AAB or iOS IPA:

```bash
# Android APK (per app)
cd apps/collector && flutter build apk --release
cd apps/leader && flutter build apk --release
cd apps/resident && flutter build apk --release
cd apps/admin && flutter build apk --release

# iOS IPA (per app, macOS only)
cd apps/collector && flutter build ipa --release
cd apps/leader && flutter build ipa --release
cd apps/resident && flutter build ipa --release
cd apps/admin && flutter build ipa --release
```

---

## Project Structure

```text
siaga-sampah-mobile/
│
├── AGENTS.md
├── DESIGN.md
├── README.md
├── pubspec.yaml                  # Workspace members + Melos scripts
│
├── apps/
│   ├── collector/
│   │   ├── AGENTS.md
│   │   ├── pubspec.yaml
│   │   └── lib/main.dart
│   │
│   ├── leader/
│   │   ├── AGENTS.md
│   │   ├── pubspec.yaml
│   │   └── lib/main.dart
│   │
│   ├── resident/
│   │   ├── AGENTS.md
│   │   ├── pubspec.yaml
│   │   └── lib/main.dart
│   │
│   └── admin/
│       ├── AGENTS.md
│       ├── pubspec.yaml
│       └── lib/main.dart
│
├── packages/
│   ├── core/
│   │   ├── pubspec.yaml
│   │   └── lib/src/
│   │       ├── constants/
│   │       ├── exceptions/
│   │       ├── extensions/
│   │       ├── network/
│   │       ├── routing/
│   │       └── utils/
│   │
│   ├── design_system/
│   │   ├── pubspec.yaml
│   │   └── lib/src/
│   │       ├── tokens/
│   │       ├── themes/
│   │       ├── typography/
│   │       ├── components/
│   │       └── layouts/
│   │
│   ├── shared/
│   │   ├── pubspec.yaml
│   │   └── lib/src/
│   │       ├── models/
│   │       ├── repositories/
│   │       ├── services/
│   │       └── providers/
│   │
│   └── features/
│       ├── authentication/
│       ├── qr_scanner/
│       └── analytics_charts/
│
└── docs/
    ├── concept/
    │   └── Laporan_Konsep.pdf
    ├── reference/
    │   └── Role_*.png           # Admin, Collector, Leader, Resident
    ├── requirements/
    │   └── requirements.md
    ├── architecture/
    │   └── architecture.md
    └── open-questions.md
```

---

## Dependency Direction

```mermaid
flowchart TB
    subgraph Applications
        A[Collector]
        B[Leader]
        C[Resident]
        D[Admin]
    end

    subgraph Shared Packages
        E[Shared Features]
        S[Shared Domain & Mock Data]
        F[Core]
        G[Design System]
    end

    A --> E & S & F & G
    B --> E & S & F & G
    C --> E & S & F & G
    D --> E & S & F & G

    E --> S & F & G
    S --> F
    G --> F
```

## Package Responsibilities

| Package | Responsibility |
| :--- | :--- |
| `core` | Technical foundations, utilities, networking, error handling |
| `design_system` | Colors, typography, reusable widgets, themes |
| `shared` | Shared business functionality, domain models, repository contracts, mock data, providers |
| `features/*` | Reusable functional modules (`authentication`, `qr_scanner`, `analytics_charts`) |
| `apps/*` | Role-specific screens, navigation, workflows, and composition |
