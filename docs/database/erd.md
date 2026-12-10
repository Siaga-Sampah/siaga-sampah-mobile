# Database ERD — Siaga Sampah (SMPKL)

> **Purpose**: PostgreSQL schema design for the future backend (MVP currently runs on seeded mock repositories).  
> **Primary sources of truth**: `AGENTS.md`, `DESIGN.md`, `README.md`, `docs/requirements/requirements.md`, `docs/architecture/architecture.md`, `docs/open-questions.md`, and the immutable domain models in `packages/shared/lib/src/models/`.  
> **Note**: This document is a *design proposal*. Items that are not explicitly decided in the source documents are listed in [§8 Open decisions](#8-open-decisions--flagged-not-silently-resolved) instead of being silently resolved.

---

## 1. Conventions

| Concern | Convention |
| :--- | :--- |
| Naming | `snake_case` for tables, columns, constraints and indexes. Table names are **plural** (`users`, `areas`, `pickup_requests`). |
| Primary key | `uuid id` with `DEFAULT gen_random_uuid()` (requires `CREATE EXTENSION IF NOT EXISTS pgcrypto;`). Role-profile tables use `user_id` as both PK and FK (1:1 with `users`). |
| Foreign keys | `ON UPDATE CASCADE`, `ON DELETE RESTRICT`. Optional (nullable) FKs use `ON DELETE SET NULL`. |
| Uniqueness | Declared as `UK` in the diagram; implemented as `UNIQUE` constraints (nullable columns can repeat `NULL` in PostgreSQL, which is desired for optional email/phone/QR fields). |
| Enums | Stored as `VARCHAR` + `CHECK` constraints (easier to extend than native PostgreSQL enum types). Values are written in **`snake_case`** — the Dart `wireValue` is converted on persistence, e.g. `inProgress` → `in_progress`, `pendingConfirmation` → `pending_confirmation`, `extraLarge` → `extra_large`. Allowed values are listed in the attribute comments and in [§5](#5-enum-reference). |
| Audit columns | Every table ends with the same 7 columns, in this order: `deleted`, `created_by`, `created_at`, `modified_by`, `modified_at`, `deleted_by`, `deleted_at`. Additional business columns are added **before** this audit block. |
| Audit defaults | `deleted BOOLEAN NOT NULL DEFAULT false`, `created_by VARCHAR(100) NOT NULL DEFAULT 'system'`, `created_at TIMESTAMPTZ NOT NULL DEFAULT now()`; the `modified_*` / `deleted_*` columns are nullable and filled by the application on update/soft-delete. |
| Soft delete | `deleted = true` plus `deleted_by` / `deleted_at`. All application queries must filter `deleted = false`. Historical rows are never hard-deleted while referenced. |
| Active leader | `user_leaders.active` marks the **single current leader of an Area**. Historical assignments are kept as rows with `active = false`. Setting one row to `true` forces every other row for that Area (and for that user) to `false` in the same transaction. |
| Money | `INTEGER` storing whole Rupiah (`25000` = `Rp25.000`). No decimal fraction is used in MVP. |
| Timestamps | `TIMESTAMPTZ` for all instants; `DATE` for calendar-only values (`pickup_date`); `TIME` for wall-clock `pickup_time`. |
| Status text | UI copy is Indonesian (`OQ-014`), but persisted status values follow `snake_case` enum keys, not display labels. |

---

## 2. Entity-Relationship Diagram

```mermaid
erDiagram
    roles ||--o{ users : "has"
    users ||--o| user_admins : "admin profile"
    users ||--o| user_leaders : "leader profile"
    users ||--o| user_residents : "resident profile"
    users ||--o| user_collectors : "collector profile"

    areas ||--o{ user_leaders : "led by one active"
    areas ||--o{ user_collectors : "assigned to"
    areas ||--o{ user_residents : "registered in"
    areas ||--o{ resident_qrs : "issues"
    resident_qrs ||--o| user_residents : "redeemed as"

    areas ||--o{ pickup_requests : "requests in"
    user_residents ||--o{ pickup_requests : "submits"
    users ||--o{ pickup_requests : "reviews"

    areas ||--o{ collection_scans : "scanned at"
    user_collectors ||--o{ collection_scans : "performs"

    areas ||--o{ dues_payments : "billed in"
    user_residents ||--o{ dues_payments : "owes"
    users ||--o{ dues_payments : "confirms"

    areas ||--o{ cash_handovers : "handover in"
    user_leaders ||--o{ cash_handovers : "submits"
    user_collectors ||--o{ cash_handovers : "confirms"

    roles {
        uuid id PK
        varchar code UK "admin/leader/resident/collector"
        varchar label "Administrator/Ketua RT/Warga/Petugas"
        text description "nullable"
        boolean deleted "default false"
        varchar created_by "default system"
        timestamptz created_at "default now"
        varchar modified_by "nullable"
        timestamptz modified_at "nullable"
        varchar deleted_by "nullable"
        timestamptz deleted_at "nullable"
    }

    users {
        uuid id PK
        uuid role_id FK "-> roles.id"
        varchar username UK "nullable admin login"
        varchar email UK "nullable"
        varchar phone UK "nullable"
        varchar password_hash "nullable hashed password"
        varchar name "nullable until profile set"
        boolean is_active "default true"
        boolean deleted "default false"
        varchar created_by "default system"
        timestamptz created_at "default now"
        varchar modified_by "nullable"
        timestamptz modified_at "nullable"
        varchar deleted_by "nullable"
        timestamptz deleted_at "nullable"
    }

    user_admins {
        uuid user_id PK, FK "-> users.id"
        boolean deleted "default false"
        varchar created_by "default system"
        timestamptz created_at "default now"
        varchar modified_by "nullable"
        timestamptz modified_at "nullable"
        varchar deleted_by "nullable"
        timestamptz deleted_at "nullable"
    }

    user_leaders {
        uuid user_id PK, FK "-> users.id"
        uuid area_id FK "-> areas.id nullable until scan"
        boolean active "default false one per area"
        boolean deleted "default false"
        varchar created_by "default system"
        timestamptz created_at "default now"
        varchar modified_by "nullable"
        timestamptz modified_at "nullable"
        varchar deleted_by "nullable"
        timestamptz deleted_at "nullable"
    }

    user_residents {
        uuid user_id PK, FK "-> users.id"
        uuid area_id FK "-> areas.id nullable until scan"
        uuid resident_qr_id FK, UK "-> resident_qrs.id nullable"
        varchar address "nullable Blok A2 No 05"
        smallint family_count "default 0"
        boolean deleted "default false"
        varchar created_by "default system"
        timestamptz created_at "default now"
        varchar modified_by "nullable"
        timestamptz modified_at "nullable"
        varchar deleted_by "nullable"
        timestamptz deleted_at "nullable"
    }

    user_collectors {
        uuid user_id PK, FK "-> users.id"
        uuid area_id FK "-> areas.id nullable until scan"
        uuid collector_qr UK "CollectorID QR UUID"
        boolean deleted "default false"
        varchar created_by "default system"
        timestamptz created_at "default now"
        varchar modified_by "nullable"
        timestamptz modified_at "nullable"
        varchar deleted_by "nullable"
        timestamptz deleted_at "nullable"
    }

    areas {
        uuid id PK
        varchar rt_no "RT number"
        varchar rw_no "RW number"
        varchar kelurahan "sub district"
        varchar kecamatan "district"
        varchar city "city"
        uuid area_qr UK "AreaID QR UUID"
        boolean is_active "default true"
        boolean deleted "default false"
        varchar created_by "default system"
        timestamptz created_at "default now"
        varchar modified_by "nullable"
        timestamptz modified_at "nullable"
        varchar deleted_by "nullable"
        timestamptz deleted_at "nullable"
    }

    resident_qrs {
        uuid id PK
        uuid qr_code UK "ResidentID QR UUID"
        uuid area_id FK "-> areas.id"
        boolean is_used "default false"
        boolean deleted "default false"
        varchar created_by "default system"
        timestamptz created_at "default now"
        varchar modified_by "nullable"
        timestamptz modified_at "nullable"
        varchar deleted_by "nullable"
        timestamptz deleted_at "nullable"
    }

    pickup_requests {
        uuid id PK
        uuid area_id FK "-> areas.id"
        uuid resident_id FK "-> user_residents.user_id"
        varchar resident_name "snapshot at submit"
        varchar address "snapshot at submit"
        varchar event_type "Pernikahan/Ulang tahun"
        date pickup_date "H+1 minimum"
        time pickup_time "app formats WIB"
        varchar status "submitted/reviewed/scheduled/completed/rejected"
        text notes "nullable"
        uuid reviewed_by FK "-> users.id nullable leader"
        timestamptz reviewed_at "nullable"
        varchar rejection_reason "nullable"
        boolean deleted "default false"
        varchar created_by "default system"
        timestamptz created_at "default now submission time"
        varchar modified_by "nullable"
        timestamptz modified_at "nullable"
        varchar deleted_by "nullable"
        timestamptz deleted_at "nullable"
    }

    collection_scans {
        uuid id PK
        uuid area_id FK "-> areas.id"
        uuid collector_id FK "-> user_collectors.user_id"
        timestamptz started_at "01 Mulai"
        varchar arrival_photo_path "live camera only"
        timestamptz completed_at "nullable 02 Selesai"
        varchar completion_photo_path "nullable live camera"
        varchar estimated_volume "small/medium/large/extra_large"
        integer volume_liters "nullable custom volume"
        varchar dominant_category "organic/inorganic/mixed nullable"
        varchar status "in_progress/completed"
        boolean deleted "default false"
        varchar created_by "default system"
        timestamptz created_at "default now"
        varchar modified_by "nullable"
        timestamptz modified_at "nullable"
        varchar deleted_by "nullable"
        timestamptz deleted_at "nullable"
    }

    dues_payments {
        uuid id PK
        uuid area_id FK "-> areas.id"
        uuid resident_id FK "-> user_residents.user_id"
        varchar resident_name "snapshot"
        smallint period_month "1-12"
        smallint period_year "2026"
        integer amount "IDR whole rupiah"
        varchar method "cash/bank_transfer/qris"
        varchar status "unpaid/pending_confirmation/paid/rejected"
        varchar token UK "nullable TUN-YYMM-NNN"
        timestamptz paid_at "nullable"
        timestamptz confirmed_at "nullable"
        uuid confirmed_by FK "-> users.id nullable leader"
        varchar rejection_reason "nullable"
        boolean deleted "default false"
        varchar created_by "default system"
        timestamptz created_at "default now"
        varchar modified_by "nullable"
        timestamptz modified_at "nullable"
        varchar deleted_by "nullable"
        timestamptz deleted_at "nullable"
    }

    cash_handovers {
        uuid id PK
        uuid area_id FK "-> areas.id"
        uuid leader_id FK "-> user_leaders.user_id"
        uuid collector_id FK "-> user_collectors.user_id"
        integer nominal "IDR whole rupiah"
        varchar proof_photo_path "live camera photo"
        varchar status "waiting_confirmation/confirmed"
        timestamptz submitted_at "Serah Terima Kas"
        timestamptz confirmed_at "nullable"
        boolean deleted "default false"
        varchar created_by "default system"
        timestamptz created_at "default now"
        varchar modified_by "nullable"
        timestamptz modified_at "nullable"
        varchar deleted_by "nullable"
        timestamptz deleted_at "nullable"
    }
```

---

## 3. Table reference

| Table | Purpose | Source entity |
| :--- | :--- | :--- |
| `roles` | Lookup for the four roles (`admin`, `leader`, `resident`, `collector`). | `Role` enum + user request |
| `users` | Common identity & credentials: email, phone, hashed password, display name, active flag. | `UserProfile` + user request |
| `user_admins` | Admin-specific profile details (reserved for future admin attributes). | `UserProfile(role: admin)` |
| `user_leaders` | Leader profile bound to an Area after scanning `AreaID`; `active` marks the single current leader. | `UserProfile(role: leader)` |
| `user_residents` | Resident profile: Area, `ResidentID` QR, block/address, family count. | `UserProfile(role: resident)` |
| `user_collectors` | Collector profile: Area, `CollectorID` QR. Normalizes `Area.collectorIds`. | `UserProfile(role: collector)` + `Area.collectorIds` |
| `areas` | Neighborhood (RT) managed by Admin; holds the `AreaID` QR. | `Area` |
| `resident_qrs` | Pool of unassigned `ResidentID` UUID QRs generated by Leader. | `MockDataSource.unassignedResidentQrCodes` |
| `pickup_requests` | Additional/event pickup request (H-1, max 5/day per RT). | `PickupRequest` |
| `collection_scans` | Collector `01 Mulai` / `02 Selesai` scans with photo proof + volume. | `CollectionScan` |
| `dues_payments` | Monthly cash sanitation dues per resident per period. | `DuesPayment` |
| `cash_handovers` | Leader → Collector cash deposit with photo proof. | `CashHandover` |

### 3.1 Primary / foreign / unique keys at a glance

| Table | Primary key | Foreign keys | Unique constraints |
| :--- | :--- | :--- | :--- |
| `roles` | `id` | — | `code` |
| `users` | `id` | `role_id → roles.id` | `username`, `email`, `phone` |
| `user_admins` | `user_id` | `user_id → users.id` | `user_id` (PK) |
| `user_leaders` | `user_id` | `user_id → users.id`, `area_id → areas.id` | `user_id` (PK); partial unique on `(area_id)` and `(user_id)` where `active = true` |
| `user_residents` | `user_id` | `user_id → users.id`, `area_id → areas.id`, `resident_qr_id → resident_qrs.id` | `user_id` (PK), `resident_qr_id` |
| `user_collectors` | `user_id` | `user_id → users.id`, `area_id → areas.id` | `user_id` (PK), `collector_qr` |
| `areas` | `id` | — | `area_qr`, `(rt_no, rw_no, kelurahan, kecamatan, city)` |
| `resident_qrs` | `id` | `area_id → areas.id` | `qr_code` |
| `pickup_requests` | `id` | `area_id`, `resident_id → user_residents.user_id`, `reviewed_by → users.id` | — |
| `collection_scans` | `id` | `area_id`, `collector_id → user_collectors.user_id` | — |
| `dues_payments` | `id` | `area_id`, `resident_id → user_residents.user_id`, `confirmed_by → users.id` | `token`, `(resident_id, period_year, period_month)` |
| `cash_handovers` | `id` | `area_id`, `leader_id → user_leaders.user_id`, `collector_id → user_collectors.user_id` | — |

---

## 4. Indexing strategy

| Table | Index | Why |
| :--- | :--- | :--- |
| `users` | `UNIQUE (email)`, `UNIQUE (phone)`, `UNIQUE (username)`, `INDEX (role_id)` | Login lookups and role filtering. |
| `users` | `INDEX (id) WHERE deleted = false` | Partial index so soft-deleted accounts do not bloat active-user queries. |
| `areas` | `UNIQUE (area_qr)` | Leader `AreaID` scan (`FR-AUTH-002`). |
| `areas` | `UNIQUE (rt_no, rw_no, kelurahan, kecamatan, city)` | One Area per RT; Admin search/list. |
| `user_leaders` | `UNIQUE INDEX (area_id) WHERE active = true AND deleted = false` | Guarantees **one active leader per Area**; historical rows stay with `active = false`. |
| `user_leaders` | `UNIQUE INDEX (user_id) WHERE active = true AND deleted = false` | Guarantees a leader is active in **only one Area** at a time. |
| `user_collectors` | `UNIQUE (collector_qr)`, `INDEX (area_id)` | Collector `CollectorID` scan and "collectors of an area". |
| `user_residents` | `INDEX (area_id)` | Leader `Data Warga` list (`FR-LEADER-002`). |
| `resident_qrs` | `UNIQUE (qr_code)`, `INDEX (area_id, is_used)` | Resident `ResidentID` scan; finding unused issued QRs. |
| `pickup_requests` | `INDEX (area_id, pickup_date)`, `INDEX (resident_id)`, `INDEX (status)` | **Quota check** (max 5/day per RT), Leader Today/Future view, Collector Today-only + `scheduled` view. |
| `collection_scans` | `INDEX (area_id, started_at DESC)`, `INDEX (collector_id, started_at DESC)`, `INDEX (status)` | Scan proof list with date/status filters and analytics. |
| `dues_payments` | `UNIQUE (resident_id, period_year, period_month)` | One bill per resident per month; prevents duplicate dues rows. |
| `dues_payments` | `INDEX (area_id, period_year, period_month)`, `INDEX (status)`, `UNIQUE (token)` | Leader `Iuran` filters, cash-token verification, analytics aggregation. |
| `cash_handovers` | `INDEX (collector_id, status)`, `INDEX (area_id, submitted_at DESC)` | Collector pending-deposit banner and deposit history. |

### 4.1 Enforcing the single active leader

The `active` flag is authoritative, with two layers of protection:

1. **Application service / trigger (required behavior)**: when a `user_leaders` row is set to `active = true`, all **other** rows sharing the same `area_id` **and** all other rows sharing the same `user_id` are updated to `active = false` in the **same transaction**. This is the "force-change to false" rule; a `BEFORE INSERT OR UPDATE` trigger is the strongest place to implement it, but a service-layer transaction is acceptable if all writes go through it.
2. **Partial unique indexes (safety net)**: the two indexes above make a concurrent double-activation impossible even if the first layer is bypassed.

```sql
CREATE UNIQUE INDEX uq_user_leaders_active_area
  ON user_leaders (area_id) WHERE active = true AND deleted = false;

CREATE UNIQUE INDEX uq_user_leaders_active_user
  ON user_leaders (user_id) WHERE active = true AND deleted = false;
```

> The **H-1 rule** (`pickup_date >= today + 1`) and the **5 requests/day** quota are business rules enforced in the repository/domain layer (`MockPickupRequestRepository`). PostgreSQL cannot express "max 5 rows per group" with a plain constraint; the composite index above makes the pre-insert `COUNT` query cheap. A future implementation could enforce it with a trigger.

---

## 5. Enum reference

Stored as `VARCHAR` + `CHECK` constraints in **`snake_case`**. Values are converted from the Dart enum `wireValue`s (`packages/shared/lib/src/models/enums.dart`) before persistence (e.g. `inProgress` → `in_progress`).

| Column | Allowed values | CHECK example |
| :--- | :--- | :--- |
| `roles.code` | `admin`, `leader`, `resident`, `collector` | `code IN ('admin','leader','resident','collector')` |
| `pickup_requests.status` | `submitted`, `reviewed`, `scheduled`, `completed`, `rejected` | `status IN (...)` |
| `collection_scans.status` | `in_progress`, `completed` | `status IN ('in_progress','completed')` |
| `collection_scans.estimated_volume` | `small`, `medium`, `large`, `extra_large` | capacities: 120 L / 320 L / 450 L / 800 L |
| `collection_scans.dominant_category` | `organic`, `inorganic`, `mixed` | `NULL` allowed until `02 Selesai` |
| `dues_payments.method` | `cash`, `bank_transfer`, `qris` | only `cash` active in MVP (`OQ-005`) |
| `dues_payments.status` | `unpaid`, `pending_confirmation`, `paid`, `rejected` | `unpaid → pending_confirmation → paid \| rejected` |
| `cash_handovers.status` | `waiting_confirmation`, `confirmed` | `waiting_confirmation → confirmed` |

---

## 6. Relationship cardinalities

| Relationship | Cardinality | Meaning |
| :--- | :--- | :--- |
| `roles` → `users` | 1 : N | Each user has exactly one role; a role has many users. |
| `users` → `user_admins` / `user_leaders` / `user_residents` / `user_collectors` | 1 : 0..1 | Exactly one profile detail table is populated, matching `users.role_id`. |
| `areas` → `user_leaders` | 1 : N history, **1 active** | Leader auto-bound to Area via `AreaID` scan; `user_leaders.active` selects the current leader. |
| `areas` → `user_collectors` | 1 : N | Replaces `Area.collectorIds` list; supports multiple collectors per Area. |
| `areas` → `user_residents` | 1 : N | Residents registered under an RT. |
| `areas` → `resident_qrs` | 1 : N | Leader generates unassigned `ResidentID` QRs for the Area. |
| `resident_qrs` → `user_residents` | 1 : 0..1 | A QR becomes a resident profile once scanned and completed. |
| `areas` → `pickup_requests` | 1 : N | Requests scoped to an RT. |
| `user_residents` → `pickup_requests` | 1 : N | Resident submits requests. |
| `users` → `pickup_requests` | 1 : N (reviewer) | Leader reviews (approve/reject); stored in `reviewed_by`. |
| `areas` / `user_collectors` → `collection_scans` | 1 : N | Collector performs start/finish scans at an Area. |
| `areas` / `user_residents` → `dues_payments` | 1 : N | Monthly bill per resident per RT. |
| `users` → `dues_payments` | 1 : N (confirmer) | Leader confirms cash payment. |
| `areas` / `user_leaders` / `user_collectors` → `cash_handovers` | 1 : N | Leader submits, Collector confirms a deposit. |

---

## 7. Domain-model → table mapping

| Dart model (`packages/shared`) | Table(s) | Notes |
| :--- | :--- | :--- |
| `Role` | `roles` | Lowercase wire values used as `code`. |
| `UserProfile` | `users` + one of the 4 `user_*` tables | `name` moved to common `users`; role-specific fields split per request. |
| `Area` | `areas` + `user_collectors` | `collectorIds: List<String>` normalized into FKs + `collector_qr`. |
| `PickupRequest` | `pickup_requests` | `createdAt` → audit `created_at`; `reviewedAt` / `rejectionReason` kept. |
| `CollectionScan` | `collection_scans` | Photo paths stored as `VARCHAR` (live camera only); enum values persisted in `snake_case`. |
| `DuesPayment` | `dues_payments` | `MonthYear period` → `period_month` + `period_year`. |
| `CashHandover` | `cash_handovers` | `submittedAt` kept separately from audit `created_at`. |
| `PaymentReceipt` | derived view of `dues_payments` | Not persisted; generated from a settled dues row. |
| `AnalyticsSnapshot`, `MonthlyTrendPoint` | derived views / queries | Aggregations over scans, dues, handovers, residents. Not persisted. |
| `MockDataSource.unassignedResidentQrCodes` | `resident_qrs` | Persists the offline-issued QR pool. |

---

## 8. Open decisions — flagged, not silently resolved

> **Resolved by stakeholder feedback on this ERD**: (a) table names are plural, (b) enum values use `snake_case`, and (c) `user_leaders.active` enforces a single active leader per Area with historical rows retained.

The following items are **not** explicitly settled by `docs/open-questions.md`; they still need stakeholder confirmation before being treated as final:

1. **Admin login identifier** — `FR-AUTH-001` specifies hardcoded `admin` / `admin` username+password, while this schema also adds `email`, `phone` and `password_hash` on `users` (as requested). Both `username` and `email`/`phone` columns exist; which identifier is authoritative at login is a product decision.
2. **Period granularity** — `MonthYear` is stored as two `SMALLINT`s. An alternative is `period DATE` (first day of month); both preserve the same semantics.
3. **Photo storage** — MVP stores camera-only local paths as text (`arrival_photo_path`, `completion_photo_path`, `proof_photo_path`). If the backend stores files in object storage, these columns should hold object keys/URLs instead.
4. **Scan ↔ pickup link** — the Dart `CollectionScan` does not reference a `PickupRequest`. A future FK `pickup_request_id` on `collection_scans` would let field scans satisfy approved pickups; it is intentionally omitted here to stay faithful to the current domain model.
5. **Role-profile consistency** — `users.role_id` and the populated `user_*` row are kept in sync by the application. Stronger enforcement would use a composite FK `(user_id, role_id)` with a matching unique constraint on each profile table; deferred until roles can change.
6. **`deleted` filter policy** — every query must exclude soft-deleted rows. Global query filters/conventions are an implementation choice left to the backend layer.
