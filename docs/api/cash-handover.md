# API Contract — Cash Handover (`/v1/cash-handovers`)

> Shared conventions: [README.md](README.md). Leader → Collector cash deposit (`OQ-005`, `FR-LEADER-005`, `FR-COLLECTOR-004`).  
> Domain source: `CashHandoverRepository`, `CashHandover`, `HandoverStatus` in `packages/shared`.

## Endpoints

| Method | Path | Description | Roles |
| :--- | :--- | :--- | :--- |
| `GET` | `/v1/cash-handovers` | Handover history for an Area | admin, leader, collector |
| `GET` | `/v1/cash-handovers/pending` | Awaiting Collector confirmation | collector |
| `POST` | `/v1/cash-handovers` | Submit deposit + photo proof | leader |
| `POST` | `/v1/cash-handovers/{id}/confirm` | One-tap `Konfirmasi Setoran` | collector |

---

## Cash handover object

```json
{
  "id": "70000000-0000-4000-8000-000000000001",
  "area_id": "a1000000-0000-4000-8000-000000000003",
  "leader_id": "20000000-0000-4000-8000-000000000001",
  "collector_id": "20000000-0000-4000-8000-000000000002",
  "nominal": 650000,
  "proof_photo_path": "proofs/2026-12/handover-01.jpg",
  "status": "waiting_confirmation",
  "submitted_at": "2026-12-09T16:00:00+07:00",
  "confirmed_at": null
}
```

- `status`: `waiting_confirmation` | `confirmed`.
- `nominal` is whole Rupiah. `proof_photo_path` is a live-camera photo path/key.

---

## 1. `GET /v1/cash-handovers`

```http
GET /v1/cash-handovers?area_id=a1000000-0000-4000-8000-000000000003&page=1&per_page=20
Authorization: Bearer <access_token>
```

| Query param | Type | Rule |
| :--- | :--- | :--- |
| `area_id` | UUID | Required; non-admin callers are restricted to their own Area. |
| `status` | enum | Optional: `waiting_confirmation` / `confirmed`. |
| `page`, `per_page` | integer | Pagination, defaults `1` / `20`. |

### Response `200 OK`

```json
{
  "data": [
    {
      "id": "70000000-0000-4000-8000-000000000001",
      "area_id": "a1000000-0000-4000-8000-000000000003",
      "leader_id": "20000000-0000-4000-8000-000000000001",
      "collector_id": "20000000-0000-4000-8000-000000000002",
      "nominal": 650000,
      "proof_photo_path": "proofs/2026-12/handover-01.jpg",
      "status": "waiting_confirmation",
      "submitted_at": "2026-12-09T16:00:00+07:00",
      "confirmed_at": null
    }
  ],
  "meta": { "page": 1, "per_page": 20, "total": 2, "total_pages": 1 }
}
```

Sorted by `submitted_at` descending.

---

## 2. `GET /v1/cash-handovers/pending`

Drives the Collector's `Setoran Kas` banner. The absence of a pending handover is normal.

```http
GET /v1/cash-handovers/pending?area_id=a1000000-0000-4000-8000-000000000003
Authorization: Bearer <access_token>
```

### Response `200 OK` (none)

```json
{ "data": null }
```

### Response `200 OK` (pending)

```json
{
  "data": {
    "id": "70000000-0000-4000-8000-000000000001",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "leader_id": "20000000-0000-4000-8000-000000000001",
    "collector_id": "20000000-0000-4000-8000-000000000002",
    "nominal": 650000,
    "proof_photo_path": "proofs/2026-12/handover-01.jpg",
    "status": "waiting_confirmation",
    "submitted_at": "2026-12-09T16:00:00+07:00",
    "confirmed_at": null
  }
}
```

- The backend returns the **oldest** `waiting_confirmation` row for the Area. The schema permits several pending rows, but the MVP flow expects one at a time; the UI only shows one.
- `area_id` must match the Collector's Area, else `403 permission_denied`.

---

## 3. `POST /v1/cash-handovers`

Leader submits `Serah Terima Kas`: nominal + photo proof → `waiting_confirmation`. `leader_id` is derived from the Bearer token.

### Request

```http
POST /v1/cash-handovers
Authorization: Bearer <access_token>
Content-Type: application/json
Idempotency-Key: 4e9c2a71-8d3f-4b06-9a15-e2f3c4d5b6a7
```

```json
{
  "area_id": "a1000000-0000-4000-8000-000000000003",
  "collector_id": "20000000-0000-4000-8000-000000000002",
  "nominal": 650000,
  "proof_photo_path": "proofs/2026-12/handover-01.jpg"
}
```

| Field | Type | Required | Rule |
| :--- | :--- | :---: | :--- |
| `area_id` | UUID | yes | Must be the Leader's own Area, else `403 permission_denied`. |
| `collector_id` | UUID | yes | Must be a collector assigned to that Area; wrong role → `404 not_found`. |
| `nominal` | integer | yes | Must be `> 0` (`Nominal harus lebih dari 0.`). |
| `proof_photo_path` | string | yes | Non-empty live-camera photo path (`Foto bukti wajib dilampirkan.`). |

### Response `201 Created`

```json
{
  "data": {
    "id": "70000000-0000-4000-8000-000000000002",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "leader_id": "20000000-0000-4000-8000-000000000001",
    "collector_id": "20000000-0000-4000-8000-000000000002",
    "nominal": 650000,
    "proof_photo_path": "proofs/2026-12/handover-01.jpg",
    "status": "waiting_confirmation",
    "submitted_at": "2026-12-10T12:30:00+07:00",
    "confirmed_at": null
  }
}
```

### Rules & validation

- Initial status is always `waiting_confirmation`; clients cannot set `status` or `confirmed_at`.
- `submitted_at` is server-set.
- The leader account must be the **active** leader of the Area (`user_leaders.active = true`, see `docs/database/erd.md`).
- No requirement to attach individual dues receipts in MVP; the nominal is entered manually by the Leader.

### Errors

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | `nominal <= 0`, empty `proof_photo_path`, missing fields. |
| `403` | `permission_denied` | Area is not the Leader's. |
| `404` | `not_found` | Area, Leader, or Collector account unknown/wrong role. |

---

## 4. `POST /v1/cash-handovers/{id}/confirm`

Collector's one-tap `Konfirmasi Setoran`. No request body. The status locks to `confirmed` (`FR-COLLECTOR-004`).

```http
POST /v1/cash-handovers/70000000-0000-4000-8000-000000000001/confirm
Authorization: Bearer <access_token>
```

### Response `200 OK`

```json
{
  "data": {
    "id": "70000000-0000-4000-8000-000000000001",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "leader_id": "20000000-0000-4000-8000-000000000001",
    "collector_id": "20000000-0000-4000-8000-000000000002",
    "nominal": 650000,
    "proof_photo_path": "proofs/2026-12/handover-01.jpg",
    "status": "confirmed",
    "submitted_at": "2026-12-09T16:00:00+07:00",
    "confirmed_at": "2026-12-10T13:05:00+07:00"
  }
}
```

### Rules & validation

- Source status must be `waiting_confirmation`, else `409 conflict` (`Setoran sudah dikonfirmasi.`).
- Handover must belong to the Collector's Area, else `403 permission_denied`.
- Unknown ID → `404 not_found`.
- `confirmed_at` is server-set; there is no reject/undo endpoint in MVP.
- Confirmed handovers contribute to `deposit_total` in [analytics.md](analytics.md).

---

## 5. State machine

```mermaid
stateDiagram-v2
    [*] --> waiting_confirmation: leader submit (nominal + photo)
    waiting_confirmation --> confirmed: collector 1-tap confirm
    confirmed --> [*]
```
