# Siaga Sampah API Contract — Overview & Conventions

> **Audience**: Mobile app team and backend app team. This is the shared source of truth for the HTTP REST JSON API that will replace the MVP mock repositories.  
> **Primary sources of truth**: `AGENTS.md`, `docs/requirements/requirements.md`, `docs/architecture/architecture.md`, `docs/database/erd.md`, `docs/open-questions.md`, and the repository contracts in `packages/shared/lib/src/repositories/`.  
> **Status**: Design contract. Anything not settled in the source documents is listed in [§10 Open items](#10-open-items--not-in-mvp).

## Feature contracts

| Feature | Document | Main resource |
| :--- | :--- | :--- |
| Authentication & profile | [auth.md](auth.md) | `/v1/auth` |
| Area (RT) management | [area.md](area.md) | `/v1/areas` |
| Resident onboarding | [resident.md](resident.md) | `/v1/residents`, `/v1/resident-qr-codes` |
| Pickup requests | [pickup-request.md](pickup-request.md) | `/v1/pickup-requests` |
| Collection scans | [collection-scan.md](collection-scan.md) | `/v1/collection-scans` |
| Sanitation dues | [dues-payment.md](dues-payment.md) | `/v1/dues-payments` |
| Cash handover | [cash-handover.md](cash-handover.md) | `/v1/cash-handovers` |
| Analytics | [analytics.md](analytics.md) | `/v1/analytics` |
| Role: Admin | [admin.md](admin.md) | Admin-only endpoint set |
| Role: Leader | [leader.md](leader.md) | Leader-only endpoint set |
| Role: Collector | [collector.md](collector.md) | Collector-only endpoint set |

---

## 1. Base URL & versioning

```text
https://api.siaga-sampah.example/v1
```

- The version is in the **path** (`/v1`). Breaking changes require a new version (`/v2`); additive fields are non-breaking.
- All endpoints are `https` only. Requests over plain `http` are rejected.
- Base URL is injected into the app via `ApiConfig.baseUrl` (see `packages/core/lib/src/network/api_config.dart`); mobile code must not hardcode it.

## 2. Authentication — Bearer token

Every endpoint except the two login endpoints requires:

```http
Authorization: Bearer <access_token>
Content-Type: application/json
Accept: application/json
```

- Tokens are returned by `POST /v1/auth/admin/login` and `POST /v1/auth/qr/login` as `access_token` with `token_type: "Bearer"` and `expires_in` (seconds).
- The backend resolves the authenticated user, `role`, and `area_id` from the token. **Clients must never send or trust a user ID in the body for the current user** — use `/v1/auth/me` or the role-scoped endpoints instead. A user ID in a path/body is only accepted where explicitly documented (e.g. Leader managing a resident).
- Token failures:
  - Missing/malformed/expired token → `401 Unauthorized`, code `unauthorized`.
  - Valid token but wrong role / outside the user's Area → `403 Forbidden`, code `permission_denied`.
- Tokens are long-lived in MVP; a refresh-token flow is reserved for a later phase (see [§10](#10-open-items--not-in-mvp)).
- `POST /v1/auth/logout` revokes the presented token server-side.

## 3. Conventions

| Concern | Rule |
| :--- | :--- |
| JSON keys | **snake_case** in both request and response bodies (`rt_no`, `area_id`, `pickup_date`, `estimated_volume`, `resident_name`). |
| Dart mapping | The DTO layer maps snake_case JSON keys to the camelCase Dart domain models (`rt_no` → `rtNo`, `area_id` → `areaId`, `address` → `blockAddress`, etc.). Mobile code consumes domain objects, not raw JSON keys. |
| Enum values | **snake_case** on the wire (`in_progress`, `pending_confirmation`, `extra_large`). Dart `wireValue`s (`inProgress`, `pendingConfirmation`, `extraLarge`) are converted at the DTO boundary. |
| DB columns | snake_case and are an internal concern (see `docs/database/erd.md`); never exposed in JSON. |
| Identifiers | UUID v4 strings, e.g. `3f8e2c1a-9b4d-4e7f-8a21-6c5d0e9f1a11`. |
| QR payloads | Raw string `<type>:<uuid>`, where type is `area`, `collector`, `resident`, or `operation` (see `QrPayload`, `packages/core/lib/src/utils/qr_payload.dart`). Example: `area:3f8e2c1a-9b4d-4e7f-8a21-6c5d0e9f1a11`. |
| Money | `integer` in whole Rupiah: `25000` means `Rp25.000`. No decimals, no currency symbol in JSON. |
| Instants | ISO 8601 with offset: `2026-12-10T09:20:00+07:00`. Always return with `+07:00` (WIB) in MVP. |
| Dates without time | `YYYY-MM-DD` (`pickup_date`). |
| Time of day | `HH:mm` 24-hour (`08:00`). The app formats it as `08.00 WIB` for display. |
| Period | `YYYY-MM` (`2026-12`), maps to `MonthYear(year:, month:)`. |
| Lists | Paginated: `?page=1&per_page=20` (`per_page` max `100`, default `20`). Sorted newest-first unless documented otherwise. |
| Filtering | Query params named after JSON fields (`status`, `area_id`, `from`, `to`). Empty/absent means "no filter". |
| Soft delete | `DELETE` returns `204`; the row is marked `deleted = true` and never returned by any GET. Referenced rows may return `409` instead. |
| Idempotency | `POST` endpoints that create state accept an optional `Idempotency-Key` header. Recommended for pickup submission, cash payment, and handover submission. |
| Unknown fields | Ignored by the server (forward compatible). |
| Null | Explicit `null` means "clear this value" on `PATCH`; omitted fields are unchanged. |
| Content type | `application/json; charset=utf-8` for both requests and responses. |

## 4. Success response envelope

Single resource:

```json
{
  "data": {
    "id": "3f8e2c1a-9b4d-4e7f-8a21-6c5d0e9f1a11",
    "rt_no": "03",
    "rw_no": "02"
  }
}
```

Collection:

```json
{
  "data": [
    { "id": "3f8e2c1a-9b4d-4e7f-8a21-6c5d0e9f1a11", "rt_no": "03" }
  ],
  "meta": {
    "page": 1,
    "per_page": 20,
    "total": 1,
    "total_pages": 1
  }
}
```

Actions that return no body use `204 No Content` with an empty response.

## 5. Error response envelope

```json
{
  "error": {
    "code": "validation_error",
    "message": "Lengkapi data area.",
    "details": {
      "rt_no": ["RT wajib diisi."],
      "city": ["Kota wajib diisi."]
    },
    "trace_id": "01JFH8Z3K9M2P4R7T5V6W8Y0AB"
  }
}
```

- `code` is stable and machine-readable; mobile maps it to `ExceptionCode` in `packages/core/lib/src/exceptions/exception_code.dart`.
- `message` is human-readable **Indonesian** UI copy (`OQ-014`).
- `details` is present only for `validation_error`, keyed by snake_case field name.
- `trace_id` correlates client and server logs.

### 5.1 Error codes and HTTP status

| HTTP | `error.code` | When |
| :--- | :--- | :--- |
| `400` | `validation_error` | Malformed JSON, missing/invalid fields, H-1 date violation. |
| `401` | `auth_error` | Wrong username/password or invalid QR credentials. |
| `401` | `unauthorized` | Missing, malformed, or expired Bearer token. |
| `403` | `permission_denied` | Role not allowed, or resource outside the caller's Area. |
| `404` | `not_found` | Resource or QR payload does not exist. |
| `409` | `conflict` | Invalid state transition, duplicate period, referenced row on delete. |
| `422` | `quota_exceeded` | More than 5 pickup requests for one Area on one date. |
| `429` | `rate_limited` | Rate limit exceeded (infrastructure-level; reserved). |
| `500` | `unexpected_error` | Unhandled server error. |

Network failures/timeouts are client-side (`network_error`, `network_timeout`) and are not produced by the server.

## 6. Roles & permissions summary

| Endpoint group | admin | leader | resident | collector |
| :--- | :---: | :---: | :---: | :---: |
| `POST /auth/admin/login` | ✔ | — | — | — |
| `POST /auth/qr/login` | — | ✔ | ✔ | ✔ |
| `GET/PATCH /auth/me`, `POST /auth/logout` | ✔ | ✔ | ✔ | ✔ |
| `/areas` (all) | ✔ | — | — | — |
| `/residents` (all) | — | ✔ (own Area) | own profile only via `/auth/me` | — |
| `/resident-qr-codes` | — | ✔ (own Area) | — | — |
| `GET /pickup-requests` | ✔ | ✔ (own Area) | — | — |
| `GET /pickup-requests/mine` | — | — | ✔ | — |
| `GET /pickup-requests/today`, `/cancel` | — | — | — | ✔ (own Area) |
| `POST /pickup-requests`, `/count` | — | — | ✔ | — |
| `POST /pickup-requests/{id}/approve\|/reject` | — | ✔ (own Area) | — | — |
| `/collection-scans` (read) | ✔ | ✔ (own Area) | — | ✔ (own Area) |
| `/collection-scans/start\|/complete` | — | — | — | ✔ |
| `/dues-payments` (read) | ✔ | ✔ (own Area) | own via `/mine` | — |
| `POST /dues-payments` | — | — | ✔ | — |
| `POST /dues-payments/{id}/confirm\|/reject`, `/by-token` | — | ✔ (own Area) | — | — |
| `/cash-handovers` (read, submit) | ✔ | ✔ (own Area) | — | ✔ (read own Area) |
| `POST /cash-handovers/{id}/confirm`, `/pending` | — | — | — | ✔ |
| `GET /analytics` | ✔ (all RTs) | ✔ (own Area) | — | ✔ (own Area) |

"Own Area" means the `area_id` embedded in the token. Requesting another Area's resource returns `403 permission_denied`, **not** `404` (to avoid leaking existence).

## 7. Enum reference

| Enum | Wire values |
| :--- | :--- |
| role | `admin`, `leader`, `resident`, `collector` |
| pickup status | `submitted`, `reviewed`, `scheduled`, `completed`, `rejected` |
| payment status | `unpaid`, `pending_confirmation`, `paid`, `rejected` |
| payment method | `cash`, `bank_transfer`, `qris` (only `cash` active in MVP) |
| handover status | `waiting_confirmation`, `confirmed` |
| collection status | `in_progress`, `completed` |
| waste category | `organic`, `inorganic`, `mixed` |
| estimated volume | `small`, `medium`, `large`, `extra_large` (120 L / 320 L / 450 L / 800 L) |
| QR type | `area`, `collector`, `resident`, `operation` |

## 8. Business rules (shared)

- **QR onboarding** (`OQ-002`): Admin creates Areas and issues `AreaID`/`CollectorID`; Leader scans `AreaID`; Collector scans `CollectorID`; Leader generates unassigned `ResidentID`; Resident scans it then completes name + block/address.
- **Pickup** (`OQ-004`): `pickup_date` must be `>= today + 1 day` (H-1). Maximum **5 requests per Area per date**, counting all statuses. Leader sees Today & Future; Collector sees Today + `scheduled` only.
- **Dues** (`OQ-005`): **Cash only**; `Transfer Bank` and QRIS are shown but disabled. Flow: `unpaid → pending_confirmation → paid | rejected`, one record per resident per period.
- **Cash handover** (`OQ-005`): `waiting_confirmation → confirmed` after the Collector's one-tap confirmation with photo proof.
- **Collection scan** (`OQ-003`): `in_progress → completed`; both stages require a live-camera photo; `extraLarge` is written `extra_large` on the wire.
- **Active leader**: exactly one `active = true` leader per Area; historical assignments are retained (see `docs/database/erd.md` §4.1).
- **Access scope**: a user may only act on resources in their own Area.

## 9. State machines

```mermaid
stateDiagram-v2
    direction LR
    state "Pickup request" as P {
        submitted --> scheduled: leader approve
        submitted --> rejected: leader reject
        reviewed --> scheduled: leader approve
        reviewed --> rejected: leader reject
        scheduled --> rejected: collector cancel (reason)
    }
    state "Dues payment" as D {
        unpaid --> pending_confirmation: resident submit cash
        pending_confirmation --> paid: leader confirm
        pending_confirmation --> rejected: leader reject
    }
    state "Cash handover" as H {
        waiting_confirmation --> confirmed: collector confirm
    }
    state "Collection scan" as C {
        in_progress --> completed: 02 Selesai + photo + volume
    }
```

## 10. Open items — not in MVP

1. **Refresh token / rotation** — reserved for a later phase; MVP returns one access token.
2. **Bank transfer & payment gateway** — shown but disabled (`OQ-005`); `bank_transfer` / `qris` exist as enum values but must be rejected with `422` / `validation_error` in MVP.
3. **Pagination semantics for very large lists** — cursors may replace `page`/`per_page` if data grows.
4. **Rate-limit values** — not configured; `429` is reserved.
5. **Photo upload** — MVP sends a path/key string (`arrival_photo_path`, `proof_photo_path`). A multipart upload endpoint or object-storage URLs are a later decision.
6. **Push notifications / approval banner delivery** — the mobile dashboard derives its banner from `GET /pickup-requests/mine` and dues status; no push endpoint in MVP.
7. **Admin login identifier** — `username` accepts the admin's username, email, or phone; which is authoritative is flagged in `docs/database/erd.md` §8.
