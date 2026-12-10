# API Contract — Role: Admin (`apps/admin`)

> Shared conventions: [README.md](README.md). Feature details: [auth.md](auth.md), [area.md](area.md), [analytics.md](analytics.md).  
> Role code: `admin` (`Role.admin`, `NEIGHBORHOOD_COMMITTEE` label in the requirements is *not* this role). Admin is **not bound to an Area** and has cross-RT scope.

## 1. Endpoint index

| Step | Method | Path | Purpose | Feature doc |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `POST` | `/v1/auth/admin/login` | Sign in with username/email/phone + password | [auth.md](auth.md) |
| 2 | `GET` / `PATCH` | `/v1/auth/me` | Read / edit own profile | [auth.md](auth.md) |
| 3 | `GET` | `/v1/areas` | Searchable RT list | [area.md](area.md) |
| 4 | `POST` | `/v1/areas` | Create RT + generate `AreaID` / `CollectorID` QRs | [area.md](area.md) |
| 5 | `PATCH` / `DELETE` | `/v1/areas/{id}` | Edit / deactivate / soft-delete RT | [area.md](area.md) |
| 6 | `GET` | `/v1/areas/validate` | Validate a scanned QR before issuance | [area.md](area.md) |
| 7 | `POST` | `/v1/areas/{id}/qr/regenerate` | Invalidate old QRs and issue new ones | [area.md](area.md) |
| 8 | `GET` | `/v1/analytics?period=YYYY-MM` | Cross-RT operational & dues snapshot | [analytics.md](analytics.md) |
| 9 | `GET` | `/v1/pickup-requests`, `/v1/dues-payments`, `/v1/cash-handovers` | Read-only cross-RT monitoring | feature docs |

All requests require `Authorization: Bearer <access_token>` except step 1.

---

## 2. Sign in

### Request body

```http
POST /v1/auth/admin/login
Content-Type: application/json
```

```json
{
  "username": "admin",
  "password": "admin"
}
```

### Response body — `200 OK`

```json
{
  "data": {
    "user": {
      "id": "20000000-0000-4000-8000-000000000000",
      "role": "admin",
      "name": "Super Admin",
      "area_id": null,
      "address": null,
      "family_count": 0,
      "profile_complete": true
    },
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "Bearer",
    "expires_in": 86400
  }
}
```

**Rules**: `username` and `password` are required. Both empty → `400 validation_error`; wrong pair → `401 auth_error`. Admin **cannot** use `POST /v1/auth/qr/login` (`401 auth_error`).

---

## 3. Create an Area and issue QRs

### Request body

```http
POST /v1/areas
Authorization: Bearer <access_token>
Content-Type: application/json
```

```json
{
  "rt_no": "04",
  "rw_no": "02",
  "kelurahan": "Melati",
  "kecamatan": "Sukamaju",
  "city": "Kota Bekasi"
}
```

### Response body — `201 Created`

```json
{
  "data": {
    "id": "a1000000-0000-4000-8000-000000000004",
    "rt_no": "04",
    "rw_no": "02",
    "kelurahan": "Melati",
    "kecamatan": "Sukamaju",
    "city": "Kota Bekasi",
    "area_qr": "area:b1000000-0000-4000-8000-000000000004",
    "collector_qrs": [
      "collector:c1000000-0000-4000-8000-000000000004"
    ],
    "is_active": true,
    "created_at": "2026-12-10T08:15:00+07:00"
  }
}
```

**Rules**: all five fields are required and trimmed; the address tuple must be unique → `409 conflict`. `area_qr` / `collector_qrs` are server-generated and cannot be supplied by the client. Admin does **not** enter Leader/Collector names during creation (`OQ-002`).

---

## 4. Validate before regenerating

### Request

```http
GET /v1/areas/validate?qr_code=collector%3Ac1000000-0000-4000-8000-000000000003
Authorization: Bearer <access_token>
```

### Response body — `200 OK` (valid)

```json
{
  "data": {
    "valid": true,
    "qr_type": "collector",
    "area": {
      "id": "a1000000-0000-4000-8000-000000000003",
      "rt_no": "03",
      "rw_no": "02",
      "kelurahan": "Melati",
      "kecamatan": "Sukamaju",
      "city": "Kota Bekasi",
      "area_qr": "area:b1000000-0000-4000-8000-000000000003",
      "collector_qrs": [
        "collector:c1000000-0000-4000-8000-000000000003"
      ],
      "is_active": true,
      "created_at": "2026-12-01T07:00:00+07:00"
    }
  }
}
```

### Response body — `200 OK` (invalid, not an HTTP error)

```json
{
  "data": {
    "valid": false,
    "qr_type": "resident",
    "area": null,
    "reason": "unsupported_qr_type",
    "message": "QR bukan AreaID / CollectorID yang dikenali."
  }
}
```

---

## 5. Cross-RT analytics

### Request

```http
GET /v1/analytics?period=2026-12
Authorization: Bearer <access_token>
```

### Response body — `200 OK` (abbreviated; full shape in [analytics.md](analytics.md))

```json
{
  "data": {
    "period": "2026-12",
    "resident_count": 15,
    "paid_households": 9,
    "unpaid_households": 6,
    "dues_collected": 225000,
    "dues_target": 375000,
    "routine_pickups": 54,
    "extra_pickups": 12,
    "volume_m3": 12.84,
    "deposit_total": 3450000,
    "predicted_volume_m3": 13.2,
    "trend": [],
    "area_breakdown": [
      {
        "area_id": "a1000000-0000-4000-8000-000000000003",
        "rt_label": "RT 03",
        "resident_count": 5,
        "paid_households": 3,
        "dues_collected": 75000,
        "dues_target": 125000,
        "pickup_count": 22,
        "volume_m3": 4.28
      }
    ]
  }
}
```

`area_breakdown` is populated for Admin only. Omitting `area_id` returns all RTs; passing one drills down.

---

## 6. Read-only monitoring

Examples (full contracts in the linked feature docs):

```http
GET /v1/pickup-requests?page=1&per_page=20
GET /v1/dues-payments?period=2026-12&status=pending_confirmation
GET /v1/cash-handovers?page=1&per_page=20
Authorization: Bearer <access_token>
```

Admin has no write access to pickup requests, dues confirmations, handovers, or residents — those are role-scoped and return `403 permission_denied` if attempted.

---

## 7. Typical flow

```mermaid
sequenceDiagram
    participant A as Admin app
    participant API as API
    participant L as Leader
    participant C as Collector
    A->>API: POST /auth/admin/login
    API-->>A: 200 {access_token}
    A->>API: POST /areas {rt_no, rw_no, kelurahan, kecamatan, city}
    API-->>A: 201 {id, area_qr, collector_qrs}
    A->>API: GET /areas/validate?qr_code=...
    API-->>A: 200 {valid: true}
    A-->>L: share AreaID QR
    A-->>C: share CollectorID QR
    A->>API: GET /analytics?period=2026-12
    API-->>A: 200 {area_breakdown: [...]}
```

---

## 8. Admin-specific rules

| Rule | Detail |
| :--- | :--- |
| No Area binding | `area_id` is `null` in `/auth/me`; never send an `area_id` for Admin. |
| QR issuance | One `AreaID` + one `CollectorID` per Area in MVP; additional collectors are a later phase (`OQ-002`). |
| No resident management | Residents are created by Leader's `ResidentID` QR and completed by the Resident (`OQ-006`). |
| Soft delete | Deleting an Area with referenced data returns `409 conflict`; deactivate via `PATCH /v1/areas/{id}` instead. |
| Token scope | Admin token is global; still reject cross-tenant data by deployment, not by `area_id`. |
