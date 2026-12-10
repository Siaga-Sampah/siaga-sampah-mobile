# API Contract — Role: Leader / Ketua RT (`apps/leader`)

> Shared conventions: [README.md](README.md). Feature details: [auth.md](auth.md), [resident.md](resident.md), [pickup-request.md](pickup-request.md), [dues-payment.md](dues-payment.md), [cash-handover.md](cash-handover.md), [analytics.md](analytics.md).  
> Role code: `leader`. The Leader is bound to exactly one Area by scanning `AreaID`, and only one leader per Area is active (`docs/database/erd.md` §4.1).

## 1. Endpoint index

| Step | Method | Path | Purpose | Feature doc |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `POST` | `/v1/auth/qr/login` | Scan `AreaID` to sign in & bind Area | [auth.md](auth.md) |
| 2 | `GET` / `PATCH` | `/v1/auth/me` | Read / edit own profile (name) | [auth.md](auth.md) |
| 3 | `POST` | `/v1/resident-qr-codes` | Issue unassigned `ResidentID` QR | [resident.md](resident.md) |
| 4 | `GET` / `PATCH` / `DELETE` | `/v1/residents` | `Data Warga` list / edit / delete | [resident.md](resident.md) |
| 5 | `GET` | `/v1/pickup-requests` | Day-grouped Task list (Today & Future) | [pickup-request.md](pickup-request.md) |
| 6 | `POST` | `/v1/pickup-requests/{id}/approve` | `Terima` | [pickup-request.md](pickup-request.md) |
| 7 | `POST` | `/v1/pickup-requests/{id}/reject` | `Tolak` | [pickup-request.md](pickup-request.md) |
| 8 | `GET` | `/v1/dues-payments/pending` | `Perlu konfirmasi` dashboard list | [dues-payment.md](dues-payment.md) |
| 9 | `GET` | `/v1/dues-payments/by-token` | Verify resident cash token | [dues-payment.md](dues-payment.md) |
| 10 | `POST` | `/v1/dues-payments/{id}/confirm` | `Konfirmasi Lunas` | [dues-payment.md](dues-payment.md) |
| 11 | `POST` | `/v1/dues-payments/{id}/reject` | `Tolak` cash payment | [dues-payment.md](dues-payment.md) |
| 12 | `GET` / `POST` | `/v1/cash-handovers` | Deposit history / `Serah Terima Kas` | [cash-handover.md](cash-handover.md) |
| 13 | `GET` | `/v1/analytics?period=YYYY-MM&area_id=...` | RT analytics | [analytics.md](analytics.md) |

All requests require `Authorization: Bearer <access_token>` except step 1.

---

## 2. Sign in by `AreaID` QR

### Request body

```http
POST /v1/auth/qr/login
Content-Type: application/json
```

```json
{
  "qr_code": "area:b1000000-0000-4000-8000-000000000003",
  "role": "leader"
}
```

### Response body — `200 OK`

```json
{
  "data": {
    "user": {
      "id": "20000000-0000-4000-8000-000000000001",
      "role": "leader",
      "name": "Hendra Wijaya",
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

**Rules**: QR type must be `area`; a `collector:` / `resident:` QR → `401 auth_error`. The Area and the active leader account must exist → `404 not_found`. Set the name later via `PATCH /v1/auth/me`.

---

## 3. Issue `ResidentID` QR

### Request body

```http
POST /v1/resident-qr-codes
Authorization: Bearer <access_token>
Content-Type: application/json
```

```json
{
  "area_id": "a1000000-0000-4000-8000-000000000003"
}
```

### Response body — `201 Created`

```json
{
  "data": {
    "qr_code": "resident:d1000000-0000-4000-8000-000000000009",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "is_used": false,
    "created_at": "2026-12-10T09:05:00+07:00"
  }
}
```

**Rules**: `area_id` must equal the token's Area, else `403 permission_denied`. No name or address is entered here (`OQ-002`). Each QR is single-use.

---

## 4. Edit a resident (`Data Warga`)

### Request body

```http
PATCH /v1/residents/30000000-0000-4000-8000-000000000001
Authorization: Bearer <access_token>
Content-Type: application/json
```

```json
{
  "name": "Budi Santoso",
  "family_count": 5,
  "address": "Blok A2 No. 05"
}
```

### Response body — `200 OK`

```json
{
  "data": {
    "id": "30000000-0000-4000-8000-000000000001",
    "role": "resident",
    "name": "Budi Santoso",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "address": "Blok A2 No. 05",
    "family_count": 5,
    "profile_complete": true
  }
}
```

**Rules**: only `name`, `family_count`, `address` are editable (`OQ-012`); `family_count >= 1` → `400 validation_error`. `nik_kk` / `phone` are not accepted or returned in MVP.

---

## 5. Approve / reject a pickup request

### Request

```http
GET /v1/pickup-requests?area_id=a1000000-0000-4000-8000-000000000003&from=2026-12-10&status=submitted
Authorization: Bearer <access_token>
```

```http
POST /v1/pickup-requests/50000000-0000-4000-8000-000000000003/approve
Authorization: Bearer <access_token>
```

### Response body — `200 OK`

```json
{
  "data": {
    "id": "50000000-0000-4000-8000-000000000003",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "resident_id": "30000000-0000-4000-8000-000000000001",
    "resident_name": "Budi Santoso",
    "address": "Blok A2 No. 05",
    "event_type": "Pengajian",
    "pickup_date": "2026-12-12",
    "pickup_time": "09:00",
    "notes": "Mohon diambil pagi.",
    "status": "scheduled",
    "created_at": "2026-12-09T11:00:00+07:00",
    "reviewed_at": "2026-12-10T07:30:00+07:00",
    "rejection_reason": null
  }
}
```

Reject alternative — request body `{ "reason": "Jadwal bentrok dengan pengangkutan rutin." }` → same object with `status: "rejected"`. **Rules**: approve only from `submitted`/`reviewed`; cannot reject `completed`; past requests are hidden by default. The 5/day quota counts rejected requests too.

---

## 6. Confirm a cash dues payment

### Request

```http
GET /v1/dues-payments/pending?area_id=a1000000-0000-4000-8000-000000000003
Authorization: Bearer <access_token>
```

```http
POST /v1/dues-payments/40000000-0000-4000-8000-000000000002/confirm
Authorization: Bearer <access_token>
```

### Response body — `200 OK`

```json
{
  "data": {
    "id": "40000000-0000-4000-8000-000000000002",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "resident_id": "30000000-0000-4000-8000-000000000001",
    "resident_name": "Budi Santoso",
    "period": "2026-12",
    "amount": 25000,
    "method": "cash",
    "status": "paid",
    "token": "TUN-2612-002",
    "paid_at": "2026-12-10T09:20:00+07:00",
    "confirmed_at": "2026-12-10T10:05:00+07:00",
    "rejection_reason": null
  }
}
```

`GET /v1/dues-payments/by-token?token=TUN-2612-002` resolves the same record. **Rules**: only `pending_confirmation` may be confirmed/rejected → `409 conflict` otherwise; cash only (`OQ-005`).

---

## 7. Submit cash handover

### Request body

```http
POST /v1/cash-handovers
Authorization: Bearer <access_token>
Content-Type: application/json
```

```json
{
  "area_id": "a1000000-0000-4000-8000-000000000003",
  "collector_id": "20000000-0000-4000-8000-000000000002",
  "nominal": 650000,
  "proof_photo_path": "proofs/2026-12/handover-01.jpg"
}
```

### Response body — `201 Created`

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
    "submitted_at": "2026-12-10T12:30:00+07:00",
    "confirmed_at": null
  }
}
```

**Rules**: `nominal > 0`, photo required; `leader_id` comes from the token and must be the Area's active leader; the Collector must belong to that Area.

---

## 8. RT analytics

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
    "deposit_total": 1150000,
    "predicted_volume_m3": 4.6,
    "trend": [],
    "area_breakdown": []
  }
}
```

`area_id` is required for Leader and must match the token; `area_breakdown` is always `[]`.

---

## 9. Daily flow

```mermaid
flowchart TD
    A["Scan AreaID QR"] --> B["GET /auth/me"]
    B --> C["POST /resident-qr-codes<br/>issue ResidentID"]
    C --> D["GET /pickup-requests<br/>Today & Future"]
    D --> E{"Decision"}
    E -->|Terima| F["POST /{id}/approve"]
    E -->|Tolak| G["POST /{id}/reject"]
    F --> H["GET /dues-payments/pending"]
    G --> H
    H --> I["POST /{id}/confirm or /reject"]
    I --> J["POST /cash-handovers<br/>Serah Terima Kas"]
    J --> K["GET /analytics"]
```

## 10. Leader-specific rules

| Rule | Detail |
| :--- | :--- |
| Area scope | Every `area_id` must equal the token's; mismatches → `403 permission_denied`. |
| Single active leader | Setting another leader `active = true` forces this leader inactive; the token then loses Area access. |
| Past requests hidden | Leader queries default to `from = today`; no past approval allowed. |
| Cash only | `method` is always `cash`; bank transfer is not accepted in MVP. |
| No collector actions | Confirming a handover or completing a scan returns `403 permission_denied`. |
