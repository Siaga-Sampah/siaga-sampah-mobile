# API Contract — Role: Collector / Petugas (`apps/collector`)

> Shared conventions: [README.md](README.md). Feature details: [auth.md](auth.md), [pickup-request.md](pickup-request.md), [collection-scan.md](collection-scan.md), [cash-handover.md](cash-handover.md), [analytics.md](analytics.md).  
> Role code: `collector`. The Collector is bound to an Area by scanning `CollectorID`.

## 1. Endpoint index

| Step | Method | Path | Purpose | Feature doc |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `POST` | `/v1/auth/qr/login` | Scan `CollectorID` to sign in & bind Area | [auth.md](auth.md) |
| 2 | `GET` / `PATCH` | `/v1/auth/me` | Read / edit own profile (name) | [auth.md](auth.md) |
| 3 | `GET` | `/v1/pickup-requests/today` | Today's approved tasks | [pickup-request.md](pickup-request.md) |
| 4 | `POST` | `/v1/pickup-requests/{id}/cancel` | Cancel task with reason | [pickup-request.md](pickup-request.md) |
| 5 | `GET` | `/v1/collection-scans/active` | Resume an unfinished scan | [collection-scan.md](collection-scan.md) |
| 6 | `POST` | `/v1/collection-scans/start` | `01 Mulai` + arrival photo | [collection-scan.md](collection-scan.md) |
| 7 | `POST` | `/v1/collection-scans/{id}/complete` | `02 Selesai` + photo + volume | [collection-scan.md](collection-scan.md) |
| 8 | `GET` | `/v1/collection-scans` | Scan proof list with filters | [collection-scan.md](collection-scan.md) |
| 9 | `GET` | `/v1/cash-handovers/pending` | Pending deposit banner | [cash-handover.md](cash-handover.md) |
| 10 | `POST` | `/v1/cash-handovers/{id}/confirm` | One-tap `Konfirmasi Setoran` | [cash-handover.md](cash-handover.md) |
| 11 | `GET` | `/v1/analytics?period=YYYY-MM&area_id=...` | Collector analytics | [analytics.md](analytics.md) |

All requests require `Authorization: Bearer <access_token>` except step 1.

---

## 2. Sign in by `CollectorID` QR

### Request body

```http
POST /v1/auth/qr/login
Content-Type: application/json
```

```json
{
  "qr_code": "collector:c1000000-0000-4000-8000-000000000003",
  "role": "collector"
}
```

### Response body — `200 OK`

```json
{
  "data": {
    "user": {
      "id": "20000000-0000-4000-8000-000000000002",
      "role": "collector",
      "name": "Andi Pratama",
      "area_id": "a1000000-0000-4000-8000-000000000003",
      "address": null,
      "family_count": 0,
      "profile_complete": true
    },
    "is_new_user": false,
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "Bearer",
    "expires_in": 86400
  }
}
```

**Rules**: QR type must be `collector`; the QR resolves to an Area and its collector account, else `404 not_found`. Wrong QR type → `401 auth_error`.

---

## 3. Today's approved tasks

### Request

```http
GET /v1/pickup-requests/today?area_id=a1000000-0000-4000-8000-000000000003
Authorization: Bearer <access_token>
```

### Response body — `200 OK`

```json
{
  "data": [
    {
      "id": "50000000-0000-4000-8000-000000000001",
      "resident_name": "Budi Santoso",
      "address": "Blok A2 No. 05",
      "event_type": "Pernikahan",
      "pickup_date": "2026-12-10",
      "pickup_time": "08:00",
      "status": "scheduled"
    }
  ],
  "meta": { "page": 1, "per_page": 20, "total": 1, "total_pages": 1 }
}
```

**Rules**: only `pickup_date == today` **and** `status == scheduled` — past, future, rejected and submitted requests never appear. Cancel alternative: `POST /v1/pickup-requests/{id}/cancel` with body `{ "reason": "Area ditutup karena hujan deras." }` → `200 OK` with `status: "rejected"`.

---

## 4. `01 Mulai` — start a scan

### Request body

```http
POST /v1/collection-scans/start
Authorization: Bearer <access_token>
Content-Type: application/json
Idempotency-Key: 2c8b1d0e-7a3f-4c91-b5d2-6e7f8a9b0c1d
```

```json
{
  "area_id": "a1000000-0000-4000-8000-000000000003",
  "area_qr_code": "area:b1000000-0000-4000-8000-000000000003",
  "arrival_photo_path": "proofs/2026-12/arrival-02.jpg"
}
```

### Response body — `201 Created`

```json
{
  "data": {
    "id": "60000000-0000-4000-8000-000000000002",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "collector_id": "20000000-0000-4000-8000-000000000002",
    "started_at": "2026-12-10T09:00:00+07:00",
    "arrival_photo_path": "proofs/2026-12/arrival-02.jpg",
    "completed_at": null,
    "completion_photo_path": null,
    "estimated_volume": null,
    "volume_liters": null,
    "volume_cubic_meters": null,
    "dominant_category": null,
    "status": "in_progress"
  }
}
```

**Rules**: `arrival_photo_path` is required and must come from the **live camera** (gallery disabled, `NFR-SEC-001`); `area_qr_code` must resolve to `area_id`; only one in-progress scan per collector/area → `409 conflict`.

---

## 5. `02 Selesai` — complete a scan

### Request body

```http
POST /v1/collection-scans/60000000-0000-4000-8000-000000000002/complete
Authorization: Bearer <access_token>
Content-Type: application/json
```

```json
{
  "completion_photo_path": "proofs/2026-12/completion-02.jpg",
  "estimated_volume": "extra_large",
  "volume_liters": 780,
  "dominant_category": "mixed"
}
```

### Response body — `200 OK`

```json
{
  "data": {
    "id": "60000000-0000-4000-8000-000000000002",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "collector_id": "20000000-0000-4000-8000-000000000002",
    "started_at": "2026-12-10T09:00:00+07:00",
    "arrival_photo_path": "proofs/2026-12/arrival-02.jpg",
    "completed_at": "2026-12-10T10:12:00+07:00",
    "completion_photo_path": "proofs/2026-12/completion-02.jpg",
    "estimated_volume": "extra_large",
    "volume_liters": 780,
    "volume_cubic_meters": 0.78,
    "dominant_category": "mixed",
    "status": "completed"
  }
}
```

**Rules**: `estimated_volume` is snake_case (`small` / `medium` / `large` / `extra_large`); `volume_liters` defaults to 120 / 320 / 450 / 800 when omitted; only `in_progress` can complete → `409 conflict`. There is no `kg` input (`OQ-003`).

---

## 6. Confirm a cash deposit

### Request

```http
GET /v1/cash-handovers/pending?area_id=a1000000-0000-4000-8000-000000000003
Authorization: Bearer <access_token>
```

```http
POST /v1/cash-handovers/70000000-0000-4000-8000-000000000001/confirm
Authorization: Bearer <access_token>
```

### Response body — `200 OK`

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

No pending handover is `200 { "data": null }`, not an error. Confirming is one-tap, has no request body, and locks the status to `confirmed` (`OQ-005`); repeated confirmation → `409 conflict`.

---

## 7. Collector analytics

### Request

```http
GET /v1/analytics?period=2026-12&area_id=a1000000-0000-4000-8000-000000000003
Authorization: Bearer <access_token>
```

### Response body — `200 OK` (abbreviated)

```json
{
  "data": {
    "period": "2026-12",
    "resident_count": 5,
    "paid_households": 3,
    "unpaid_households": 2,
    "dues_collected": 75000,
    "dues_target": 125000,
    "routine_pickups": 18,
    "extra_pickups": 4,
    "volume_m3": 4.28,
    "organic_m3": 1.92,
    "inorganic_m3": 0.45,
    "mixed_m3": 1.91,
    "deposit_total": 1150000,
    "predicted_volume_m3": null,
    "trend": [],
    "area_breakdown": []
  }
}
```

---

## 8. Field flow

```mermaid
flowchart TD
    A["Scan CollectorID QR"] --> B["GET /pickup-requests/today"]
    B --> C["POST /collection-scans/start<br/>01 Mulai + arrival photo"]
    C --> D["POST /collection-scans/{id}/complete<br/>02 Selesai + clean photo + volume"]
    D --> E["GET /cash-handovers/pending"]
    E -->|pending| F["POST /{id}/confirm"]
    E -->|null| G["No deposit yet"]
    F --> H["GET /analytics"]
    G --> H
```

## 9. Collector-specific rules

| Rule | Detail |
| :--- | :--- |
| Today only | No past or future pickup requests in the Collector views (`OQ-004`). |
| Live camera only | Both proof photos must be camera captures; gallery paths are rejected with `400 validation_error`. |
| One active scan | A second `start` while `in_progress` exists returns `409 conflict`. |
| Simple confirmations | Deposit confirmation is one tap with no body; cannot be undone via API. |
| No resident/dues writes | Resident, dues and handover *submission* endpoints return `403 permission_denied`. |
| Area scope | Every `area_id` must match the token; mismatch → `403 permission_denied`. |
